module s #(parameter P=0)(output [7:0] o); assign o = P*3; endmodule
module t(input clk, input [7:0] d, output logic [7:0] q[2]); for (genvar i=0;i<2;i++) begin:g wire [7:0] w; s #(i+1) u(w); initial q[i]=w; always_ff @(posedge clk) q[i] <= q[i]+d; end endmodule
