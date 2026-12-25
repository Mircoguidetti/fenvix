// asserts, unique case and a function in two instances with the same names, latch enable, wide compare
module q1_u #(parameter W = 66)(input clk, input [W-1:0] a, b, input [1:0] s, output logic [W-1:0] q, output logic h);
  logic [W-1:0] m [4]; logic [W-1:0] t;
  always_comb begin unique case (s) 2'd0: t = a + b; 2'd1: t = a - b; 2'd2: t = m[s]; 2'd3: t = -m[~s]; endcase end
  always_ff @(posedge clk) begin m[s] <= t; q <= t >> s; h <= (t > {m[0][W-2:0], 1'b1}) ^ ($signed(m[1]) < $signed(a)); assert (s != 2'd3 || a[0]) else h <= 0; end
endmodule
module q1(input clk, input [65:0] a, b, input [1:0] s, output logic [65:0] q, output logic [33:0] r, output logic h, g);
  q1_u u(.clk, .a, .b, .s, .q, .h); q1_u #(34) v(.clk, .a(a[33:0]), .b(b[65:32]), .s(~s), .q(r), .h(g));
endmodule
