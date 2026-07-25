`timescale 1ns/1ps

module seqcheck #(
    parameter integer W = 5,   // Sliding window length
    parameter integer K = 3    // Required rising edges
)(
    input  wire clk,
    input  wire rst_n,         // Asynchronous active-low reset
    input  wire in_sig,
    output reg  hit            // One-clock-cycle pulse
);

    // Synchronizer
    reg sync1, sync2, prev_sync;

    // Ring buffer index and sum widths
    localparam IW = (W <= 2) ? 1 : $clog2(W);
    localparam SW = (W <= 1) ? 1 : $clog2(W + 1);

    reg [IW-1:0] index;
    reg [W-1:0]  ring_buffer;
    reg [SW-1:0] sum, next_sum;

    reg cond_prev;
    wire rise;
    reg cond_next;

    // Rising edge detection
    assign rise = sync2 & ~prev_sync;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync1       <= 1'b0;
            sync2       <= 1'b0;
            prev_sync   <= 1'b0;

            ring_buffer <= {W{1'b0}};
            index       <= {IW{1'b0}};
            sum         <= {SW{1'b0}};

            cond_prev   <= 1'b0;
            hit         <= 1'b0;
        end
        else begin
            // Two-stage synchronizer
            sync1 <= in_sig;
            sync2 <= sync1;
            prev_sync <= sync2;

            // Running sum update
            next_sum = sum - ring_buffer[index] + rise;

            sum <= next_sum;

            // Update ring buffer
            ring_buffer[index] <= rise;

            // Circular index
            if (index == W-1)
                index <= 0;
            else
                index <= index + 1'b1;

            // Threshold detection
            cond_next = (next_sum >= K);

            // Generate one-cycle pulse when threshold is crossed
            hit <= cond_next & ~cond_prev;

            // Store previous threshold state
            cond_prev <= cond_next;
        end
    end

endmodule