module w9(input clk, input [0:0] i2, input [96:0] r0, input [127:0] r1, output logic [96:0] o, output logic p);
always_ff @(posedge clk) begin o <= (((^r0)) + ((96'hffffffffffffffffffffffff - 8'sh6) - (r0 <= r1[(i2[0:0] - 0) -: 55]))); p <= r0 <= r1[(i2 - 0) -: 55]; end endmodule
module w8(input [0:0] i2, input [127:0] r1, output logic [54:0] o); assign o = r1[(i2 - 0) -: 55]; endmodule
module w7(input [0:0] i2, input [54:0] r0, input [127:0] r1, output p); assign p = r0 <= r1[(i2 - 0) -: 55]; endmodule
