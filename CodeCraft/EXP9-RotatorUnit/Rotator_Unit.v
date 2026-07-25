`timescale 1ns/1ps

module rotatorunit #(
    parameter WIDTH = 8
)(
    input  wire              clk,
    input  wire              rst_n,      // Asynchronous active-low reset
    input  wire              enable,     // Enable load/rotate
    input  wire              load,       // Synchronous load
    input  wire              dir,        // 0 = Rotate Left, 1 = Rotate Right
    input  wire [WIDTH-1:0]  data_in,
    output reg  [WIDTH-1:0]  data_out
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out <= {WIDTH{1'b0}};
        end
        else if (enable) begin
            if (load) begin
                // Load input data
                data_out <= data_in;
            end
            else begin
                if (dir)
                    // Rotate Right
                    data_out <= {data_out[0], data_out[WIDTH-1:1]};
                else
                    // Rotate Left
                    data_out <= {data_out[WIDTH-2:0], data_out[WIDTH-1]};
            end
        end
        // If enable = 0, hold the current value
    end

endmodule