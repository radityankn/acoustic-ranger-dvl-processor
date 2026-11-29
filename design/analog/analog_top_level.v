`timescale 1ns/1ps

module analog_top_level (
    `ifdef USE_POWER_PINS
    inout VDD,
    inout VSS,
    `endif
    input BETA_MULTIPLIER_INIT,
    output SIGNAL_INPUT,
    input [2:0] PGA_GAIN_CONTROL,
    input [2:0] BYPASS_PIN_CONTROL
)

endmodule