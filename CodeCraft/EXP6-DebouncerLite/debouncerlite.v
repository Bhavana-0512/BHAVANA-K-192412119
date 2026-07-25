`timescale 1ns/1ps

module debouncerlite #(
    parameter N = 5
)(
    input  wire clk,
    input  wire rst_n,       // Active-low asynchronous reset
    input  wire noisy_in,
    output reg  debounced
);

    // Counter width
    localparam CW = (N <= 2) ? 1 : $clog2(N);

    // Synchronizer registers
    reg sync1, sync2;

    // Stability counter
    reg [CW:0] count;

    // Debouncer logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync1      <= 1'b0;
            sync2      <= 1'b0;
            debounced  <= 1'b0;
            count      <= 0;
        end
        else begin
            // Two-stage synchronizer
            sync1 <= noisy_in;
            sync2 <= sync1;

            // Debouncing
            if (sync2 == debounced) begin
                count <= 0;
            end
            else begin
                if (count == N-1) begin
                    debounced <= sync2;
                    count <= 0;
                end
                else begin
                    count <= count + 1'b1;
                end
            end
        end
    end

endmodule