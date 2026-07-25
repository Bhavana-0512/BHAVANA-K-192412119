`timescale 1ns/1ps

module lightchaser #(
    parameter WIDTH = 8,
    parameter TICKS_PER_STEP = 4
)(
    input  wire              clk,
    input  wire              rst_n,      // Asynchronous active-low reset
    input  wire              enable,     // Rotate LEDs when HIGH
    output reg [WIDTH-1:0]   led_out
);

    // Counter for clock ticks
    reg [31:0] tick_count;

    // Circular left shift function
    function [WIDTH-1:0] rol1;
        input [WIDTH-1:0] data;
        begin
            rol1 = {data[WIDTH-2:0], data[WIDTH-1]};
        end
    endfunction

    // Main logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            led_out     <= {{(WIDTH-1){1'b0}}, 1'b1}; // 000...0001
            tick_count  <= 32'd0;
        end
        else if (enable) begin
            if (TICKS_PER_STEP == 1) begin
                led_out    <= rol1(led_out);
                tick_count <= 32'd0;
            end
            else if (tick_count == TICKS_PER_STEP - 1) begin
                led_out    <= rol1(led_out);
                tick_count <= 32'd0;
            end
            else begin
                tick_count <= tick_count + 1'b1;
            end
        end
        // When enable = 0, hold both LED state and counter
    end

endmodule