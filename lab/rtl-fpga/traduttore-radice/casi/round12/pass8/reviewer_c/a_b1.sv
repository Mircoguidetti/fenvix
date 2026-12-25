module sub(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] st = 3; always_ff @(posedge clk) begin q <= st; st <= st ^ d; end endmodule
module spy #(parameter W=8)(input clk, input [W-1:0] s, output logic p); always_ff @(posedge clk) p <= ^s; endmodule
module t(input clk, input [7:0] d, output [7:0] q, output [7:0] q2, output logic z, output logic [7:0] m);
  sub a(clk,d,q); sub b(clk,q,q2); bind sub spy sp(.clk(clk), .s(st), .p());
  assign z = a.sp.p ^ b.sp.p; always_ff @(negedge clk) begin m <= a.st + b.st; if (d[0]) b.sp.p <= 1; end
endmodule
