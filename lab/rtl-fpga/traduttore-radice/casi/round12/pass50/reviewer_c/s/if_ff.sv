interface ic (input logic clk); logic [15:0] q, d; logic v; always_ff @(posedge clk) if (v) q <= d; endinterface
module if_ff (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
ic u (clk); assign u.d = d, u.v = v; assign y = u.q;
endmodule
