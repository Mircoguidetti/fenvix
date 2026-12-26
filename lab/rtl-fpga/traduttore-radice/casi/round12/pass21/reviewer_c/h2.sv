interface bus; logic v; logic [3:0] s; endinterface
module leaf(input [3:0] d, output [3:0] q); assign q = d; endmodule
module ha(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); assign a.s = x; assign b.s = z;
 always @(a.s[0] or b.s) o = a.s ^ b.s;
endmodule
module hb(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 wire [3:0] as = x, bs = z;
 always @(as[0] or bs) o = as ^ bs;
endmodule
module hc(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); assign a.s = x; assign o = a.s ^ b.s;
endmodule
module hd(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 wire [3:0] as; wire [3:0] bs; assign as = x; assign o = as ^ bs;
endmodule
module he(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); assign a.s = x; assign a.s = z; assign o = a.s;
endmodule
module hf(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); assign b.s = 4'bzzzz; assign a.s = x; assign o = {3'b0, b.s === 4'bzzzz} ^ {3'b0, a.s === 4'bzzzz};
endmodule
module drv(bus a, input [3:0] x, input en); assign a.s = en ? x : 4'bz; endmodule
module hg(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); drv k(a, x, z[0]); assign o = a.s;
endmodule
module hh(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 logic [3:0] a1, a2; assign a1 = x; assign a2 = z;
 always @(posedge clk) begin if (x[3:0] / a1 > 0) o <= a2 / a1; end
endmodule
module hi(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b();
 always_ff @(posedge clk) begin a.s <= x; end always_ff @(posedge clk) o <= a.s + b.s;
endmodule
