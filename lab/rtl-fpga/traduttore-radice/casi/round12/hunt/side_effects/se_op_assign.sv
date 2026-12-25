module se_op_assign(input clk, input signed [7:0] a, input [2:0] s, output logic signed [7:0] q, output logic [15:0] r);
  always_ff @(posedge clk) begin q = a; q >>>= s; q -= 3; q *= a; q |= 1; q ^= {4{s[1:0]}}; r[7:0] <<= 1; r[7:0] += a; r[11:4] &= 8'h5a; end
endmodule
