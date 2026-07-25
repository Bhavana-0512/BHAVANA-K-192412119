`timescale 1ns/1ps

module edgehighlighter #(
    parameter USE_SYNC = 1
)(
    input  wire clk,
    input  wire rst_n,          // Asynchronous active-low reset
    input  wire in_sig,
    output reg  rise_pulse,     // 1-cycle pulse on rising edge
    output reg  fall_pulse      // 1-cycle pulse on falling edge
);

    // Synchronizer registers
    reg sync1, sync2;
    reg current_sig;
    reg prev_sig;

    // Optional 2-Flip-Flop Synchronizer
    generate
        if (USE_SYNC) begin : g_sync

            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    sync1 <= 1'b0;
                    sync2 <= 1'b0;
                end
                else begin
                    sync1 <= in_sig;
                    sync2 <= sync1;
                end
            end

            always @(*) begin
                current_sig = sync2;
            end

        end
        else begin : g_no_sync

            always @(*) begin
                current_sig = in_sig;
            end

        end
    endgenerate

    // Edge Detection
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prev_sig   <= 1'b0;
            rise_pulse <= 1'b0;
            fall_pulse <= 1'b0;
        end
        else begin
            rise_pulse <=  current_sig & ~prev_sig;
            fall_pulse <= ~current_sig &  prev_sig;

            prev_sig <= current_sig;
        end
    end

endmodule