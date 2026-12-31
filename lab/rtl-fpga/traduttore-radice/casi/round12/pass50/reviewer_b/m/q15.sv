module q15(input logic clk, rst_n, input logic [3:0] rq, output logic [3:0] g);
  logic [3:0] p; logic [7:0] dg, dr; assign dr = {rq, rq}, dg = dr & ~(dr - {4'b0, p}); assign g = dg[3:0] | dg[7:4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 4'b1; else if (|g) p <= {g[2:0], g[3]};
endmodule
