module eqd_32 #(parameter W = 32)(input clk, input [W-1:0] a, b, output logic [W-1:0] q, output logic [1:0] s, output logic [W-1:0] r);
 always_ff @(posedge clk) r <= a;
 wire [W-1:0] u = a & b, v = b & a; logic [W-1:0] r1, r2; always_ff @(posedge clk) begin r1 <= u; r2 <= v; end assign q = r1 / r2;
endmodule
