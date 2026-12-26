
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] m [16]; logic [3:0] q1; always_ff @(posedge clk) begin if (c) m[a[3:0]] = b[3:0]; q1 = m[a[3:0]]; end assign o = q1; logic [63:0] n; logic [3:0] q2; always_ff @(posedge clk) begin if (c) n[a[3:0]*4 +: 4] <= b[3:0]; q2 <= c ? b[3:0] : n[a[3:0]*4 +: 4]; end assign e = q2;
endmodule
