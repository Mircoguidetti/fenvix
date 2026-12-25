module tw_256(input clk, input [255:0] d, input [9:0] i, input [9:0] j, input we, output reg [255:0] r, output [31:0] q);
 assign q = r[j +: 32]; always @(posedge clk) begin if (we) r[i -: 16] <= d[j +: 16]; else r <= r ^ {d[254:0], d[255]}; end endmodule
