module tw_1024(input clk, input [1023:0] d, input [9:0] i, input [9:0] j, input we, output reg [1023:0] r, output [31:0] q);
 assign q = r[j +: 32]; always @(posedge clk) begin if (we) r[i -: 16] <= d[j +: 16]; else r <= r ^ {d[1022:0], d[1023]}; end endmodule
