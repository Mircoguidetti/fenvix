module v2(input clk, input [69:0] a, b, input [6:0] s, input e, output logic [139:0] r, output logic [69:0] t, output logic [7:0] c, output logic x);
  logic [69:0] m [2];
  always_ff @(posedge clk) begin
    m[0] <= a - b; m[1] <= {e, m[0][69:1]} * 70'd3;
    r <= {2{m[0] + b}}; t <= {m[1] - a} >> s[2:0]; c <= $countones(~m[1]) + 8'(m[1][s]); x <= &(m[0] | b);
  end
endmodule
