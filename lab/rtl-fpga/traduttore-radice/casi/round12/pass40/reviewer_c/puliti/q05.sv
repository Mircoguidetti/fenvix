// bind of a checker with counters, generate block names, hierarchical read
module q05c (input logic clk, input logic v, r, output logic [7:0] n); always_ff @(posedge clk) if (v && !r) n<=n+1; endmodule
module q05 (input logic clk, v, r, input logic [7:0] d, output logic [7:0] q, output logic [7:0] st); logic [7:0] x; always_ff @(posedge clk) if (v&&r) x<=d; assign q=x; assign st=chk.n; endmodule
bind q05 q05c chk(.clk(clk),.v(v),.r(r),.n());
