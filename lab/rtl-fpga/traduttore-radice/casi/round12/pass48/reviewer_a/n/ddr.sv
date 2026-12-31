module t(input logic clk, rst_n, d, output logic q, output logic [3:0] c); logic p, n, dq; assign dq = clk ? p : n;
 always_ff @(negedge rst_n or posedge clk) if (!rst_n) q <= 0; else q <= dq;
 always_ff @(negedge rst_n or posedge clk) if (!rst_n) begin p <= 0; c <= 0; end else begin p <= d; if (dq) c <= c + 1; end
 always_ff @(negedge clk) n <= p;
endmodule
