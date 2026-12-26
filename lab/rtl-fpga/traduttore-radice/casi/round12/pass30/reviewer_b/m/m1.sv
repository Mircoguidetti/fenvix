// t - clk=2
`default_nettype none
`timescale 1ns/1ps
module t(input wire clk, input wire [3:0] a, input wire we, input wire [7:0] d, output reg [7:0] q, output wire [7:0] p); reg [7:0] m[0:15]; initial $readmemh("/tmp/rev_g30_b/findings/m/rom.hex", m); reg [7:0] n[0:15]; initial $readmemh("/tmp/rev_g30_b/findings/m/part.hex", n); always @(posedge clk) begin if(we) m[a]<=d; q<=m[a]; end assign p=n[a]; endmodule
`default_nettype wire
