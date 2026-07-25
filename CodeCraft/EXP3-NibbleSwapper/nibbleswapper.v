`timescale 1ns/1ps

module nibbleswapper (
    input wire clk,
    input wire reset,
    input wire [7:0] in,
    input wire swap_en,
    output reg [7:0] out
);

always @(posedge clk or posedge reset) begin
    if (reset)
        out <= 8'h00;
    else if (swap_en)
        out <= {in[3:0], in[7:4]};  // Swap upper and lower nibbles
    else
        out <= out;                 // Hold previous output
end

endmodule