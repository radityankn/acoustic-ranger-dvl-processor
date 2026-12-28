# Custom PDN for top_level (LibreLane PDN_CFG).
#
# 1. Uses LibreLane's stock grid (stripes, rails, core ring) unchanged.
# 2. After pdngen, creates the VDD/VSS pins at the exact pad locations given in
#    the padring template DEF and straps each one to the core ring:
#
#      pad pin (Metal2) --via stack in the die margin--> Metal5 --> Metal4 ring leg
#
#    A Metal4 bar in the margin ties all fingers of one pad together, which also
#    picks up any finger that lies below the end of the ring leg.
#
#    The crossing is on Metal5 on purpose. The outer (VSS) ring leg drops via
#    stacks through Metal1..Metal4 at every VSS rail, so a VDD strap on Metal2 or
#    Metal3 would short to VSS.
#
# Only pins on the WEST die edge are supported (that is where B05's are).

set ::pad_def [file join [file dirname [file normalize [info script]]] \
    B05.def/B05/project_defs/BV/B05_BV.def]

source $::env(SCRIPTS_DIR)/openroad/common/pdn_cfg.tcl

# Returns {net {x1 y1 x2 y2} ...} in DBU for the Metal2 power pins in the DEF.
proc pad_read_pins { def nets dbu } {
    set f [open $def r]
    set text [read $f]
    close $f
    if { ![regexp {UNITS DISTANCE MICRONS (\d+)} $text -> def_dbu] } {
        error "No UNITS in $def"
    }
    set scale [expr {$dbu / $def_dbu}]
    set result {}
    set net ""
    foreach line [split $text "\n"] {
        if { [regexp {^\s*-\s+(\S+)\s+\+ NET (\S+)} $line -> pin net_name] } {
            set net [expr {$net_name in $nets ? $net_name : ""}]
        }
        if { $net ne "" && [regexp \
            {LAYER Metal2 \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)} \
            $line -> x1 y1 x2 y2] } {
            set rect {}
            foreach v [list $x1 $y1 $x2 $y2] { lappend rect [expr {$v * $scale}] }
            lappend result $net $rect
        }
    }
    return $result
}

# Special-net shapes as {net layer x1 y1 x2 y2 is_ring}; vias are expanded.
proc pad_net_shapes { nets } {
    set shapes {}
    foreach net_name $nets {
        set net [[ord::get_db_block] findNet $net_name]
        foreach swire [$net getSWires] {
            foreach box [$swire getWires] {
                if { [$box isVia] } {
                    set via [$box getBlockVia]
                    if { $via == "NULL" } { set via [$box getTechVia] }
                    lassign [$box getViaXY] vx vy
                    foreach b [$via getBoxes] {
                        lappend shapes [list $net_name \
                            [[$b getTechLayer] getName] \
                            [expr {$vx + [$b xMin]}] [expr {$vy + [$b yMin]}] \
                            [expr {$vx + [$b xMax]}] [expr {$vy + [$b yMax]}] 0]
                    }
                } else {
                    lappend shapes [list $net_name \
                        [[$box getTechLayer] getName] \
                        [$box xMin] [$box yMin] [$box xMax] [$box yMax] \
                        [expr {[$box getWireShapeType] eq "RING"}]]
                }
            }
        }
    }
    return $shapes
}

# Drops a via array filling the rectangle between two adjacent metal layers.
# It must be a VIARULE-generated via, as pdngen makes: Magic drops or shifts cuts
# when a DEF via lists its cuts as plain RECTs (XOR and Via4 spacing errors).
proc pad_add_via { swire lower x1 y1 x2 y2 } {
    set block [ord::get_db_block]
    set tech [ord::get_db_tech]
    set grid [expr {round(0.005 * $::pad_dbu)}]
    set cut [expr {round(0.26 * $::pad_dbu)}]
    set space [expr {round(0.36 * $::pad_dbu)}] ;# legal for large arrays
    set pitch [expr {$cut + $space}]
    set min_enc [expr {round(0.10 * $::pad_dbu)}]
    set w [expr {$x2 - $x1}]
    set h [expr {$y2 - $y1}]
    set upper [expr {$lower + 1}]
    set name "pad_via${lower}_${upper}_${w}_${h}"
    set via [$block findVia $name]
    if { $via == "NULL" } {
        set rule [$tech findViaGenerateRule "Via${lower}_GEN_HH"]
        if { $rule == "NULL" } { error "No via rule Via${lower}_GEN_HH" }
        set nx [expr {($w - 2 * $min_enc - $cut) / $pitch + 1}]
        set ny [expr {($h - 2 * $min_enc - $cut) / $pitch + 1}]
        # Metal enclosure that fills the rectangle, rounded down to the grid
        set ex [expr {($w - ($nx - 1) * $pitch - $cut) / 2 / $grid * $grid}]
        set ey [expr {($h - ($ny - 1) * $pitch - $cut) / 2 / $grid * $grid}]
        set via [odb::dbVia_create $block $name]
        $via setViaGenerateRule $rule
        set params [$via getViaParams]
        $params setXCutSize $cut
        $params setYCutSize $cut
        $params setXCutSpacing $space
        $params setYCutSpacing $space
        $params setXBottomEnclosure $ex
        $params setYBottomEnclosure $ey
        $params setXTopEnclosure $ex
        $params setYTopEnclosure $ey
        $params setNumCutRows $ny
        $params setNumCutCols $nx
        $params setBottomLayer [$tech findLayer Metal$lower]
        $params setCutLayer [$tech findLayer Via$lower]
        $params setTopLayer [$tech findLayer Metal$upper]
        $via setViaParams $params
    }
    odb::dbSBox_create $swire $via \
        [expr {($x1 + $x2) / 2 / $grid * $grid}] \
        [expr {($y1 + $y2) / 2 / $grid * $grid}] "STRIPE"
}

proc pad_connect {} {
    set block [ord::get_db_block]
    set tech [ord::get_db_tech]
    set ::pad_dbu [$tech getDbUnitsPerMicron]
    set nets [concat $::env(VDD_NETS) $::env(GND_NETS)]
    set grid [pad_net_shapes $nets]
    set pins [pad_read_pins $::pad_def $nets $::pad_dbu]

    # The via stack sits in the empty margin between the die edge and the rows
    set die_x [[$block getDieArea] xMin]
    set core_x [[$block getCoreArea] xMin]
    set stack_x1 [expr {$die_x + round(1.2 * $::pad_dbu)}]
    set stack_x2 [expr {$core_x - round(1.0 * $::pad_dbu)}]
    if { $stack_x2 - $stack_x1 < 2 * $::pad_dbu } {
        error "Left die margin is too small for the pad via stack"
    }

    set keep [expr {round(0.36 * $::pad_dbu)}]
    set new {}
    foreach net_name $nets {
        set rects {}
        foreach { n rect } $pins {
            if { $n eq $net_name } { lappend rects $rect }
        }
        if { [llength $rects] == 0 } {
            error "No Metal2 pin for $net_name in $::pad_def"
        }

        # Outermost vertical Metal4 ring leg on the west side
        set ring {}
        foreach s $grid {
            lassign $s n layer rx1 ry1 rx2 ry2 is_ring
            if { $is_ring && $n eq $net_name && $layer eq "Metal4" \
                && $rx2 - $rx1 < $ry2 - $ry1 \
                && ($ring eq "" || $rx1 < [lindex $ring 0]) } {
                set ring [list $rx1 $ry1 $rx2 $ry2]
            }
        }
        if { $ring eq "" } { error "No Metal4 ring leg found for $net_name" }
        lassign $ring rx1 ry1 rx2 ry2

        set net [$block findNet $net_name]
        set bterm [$block findBTerm $net_name]
        if { $bterm == "NULL" } {
            set bterm [odb::dbBTerm_create $net $net_name]
            $bterm setSigType [$net getSigType]
            $bterm setIoType "INOUT"
        }
        # The pad locations must be the only pins of this net
        foreach bpin [$bterm getBPins] { odb::dbBPin_destroy $bpin }

        set swire [odb::dbSWire_create $net "ROUTED"]
        set wires {}
        set bar_y1 ""
        set bar_y2 ""
        set hits 0
        foreach rect $rects {
            lassign $rect x1 y1 x2 y2
            if { $x1 != $die_x } {
                error "$net_name pin ($rect) is not on the west die edge"
            }
            set bpin [odb::dbBPin_create $bterm]
            odb::dbBox_create $bpin [$tech findLayer Metal2] $x1 $y1 $x2 $y2
            $bpin setPlacementStatus "FIRM"

            lappend wires [list Metal2 $x1 $y1 $stack_x2 $y2]
            foreach lower {2 3 4} {
                pad_add_via $swire $lower $stack_x1 $y1 $stack_x2 $y2
            }
            if { $bar_y1 eq "" || $y1 < $bar_y1 } { set bar_y1 $y1 }
            if { $bar_y2 eq "" || $y2 > $bar_y2 } { set bar_y2 $y2 }

            # Strap to the ring where the finger faces the ring leg
            set oy1 [expr {$y1 > $ry1 ? $y1 : $ry1}]
            set oy2 [expr {$y2 < $ry2 ? $y2 : $ry2}]
            if { $oy2 - $oy1 >= $::pad_dbu } {
                lappend wires [list Metal5 $stack_x1 $y1 $rx2 $y2]
                incr hits
                # Keep clear of via cuts pdngen already placed (ring corner):
                # overlapping cuts are DRC errors, and Metal5 joins there anyway
                foreach s $grid {
                    lassign $s n layer vx1 vy1 vx2 vy2
                    if { $n eq $net_name && $layer eq "Via4" \
                        && $vx1 < $rx2 && $vx2 > $rx1 \
                        && $vy1 - $keep < $oy2 && $vy2 + $keep > $oy1 } {
                        if { $oy2 - $vy2 > $vy1 - $oy1 } {
                            set oy1 [expr {$vy2 + $keep}]
                        } else {
                            set oy2 [expr {$vy1 - $keep}]
                        }
                    }
                }
                if { $oy2 - $oy1 >= $::pad_dbu } {
                    pad_add_via $swire 4 $rx1 $oy1 $rx2 $oy2
                }
            }
        }
        if { $hits == 0 } { error "No $net_name finger faces its ring leg" }
        lappend wires [list Metal4 $stack_x1 $bar_y1 $stack_x2 $bar_y2]

        foreach w $wires {
            lassign $w layer x1 y1 x2 y2
            odb::dbSBox_create $swire [$tech findLayer $layer] \
                $x1 $y1 $x2 $y2 "STRIPE"
            lappend new [concat $net_name $w]
        }
        puts "\[INFO\] $net_name: [llength $rects] pad fingers, $hits strapped to the core ring"
    }

    # Refuse to continue if a strap comes within 0.6um of the other net
    set space [expr {round(0.6 * $::pad_dbu)}]
    foreach a $new {
        lassign $a na la ax1 ay1 ax2 ay2
        foreach b [concat $grid $new] {
            lassign $b nb lb bx1 by1 bx2 by2
            if { $na ne $nb && $la eq $lb \
                && $ax1 < $bx2 + $space && $bx1 < $ax2 + $space \
                && $ay1 < $by2 + $space && $by1 < $ay2 + $space } {
                error "$na pad strap ($a) is too close to $nb shape ($b)"
            }
        }
    }
}

# LibreLane calls pdngen right after reading this file; hook in behind it.
if { [info commands pad_orig_pdngen] eq "" } {
    rename pdngen pad_orig_pdngen
    proc pdngen { args } {
        pad_orig_pdngen {*}$args
        pad_connect
    }
}
