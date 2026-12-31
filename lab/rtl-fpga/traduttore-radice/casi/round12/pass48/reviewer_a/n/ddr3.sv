module t(input logic clk, arst, d, input logic [3:0] x, output logic q); logic p, dq; assign dq = clk ? p : d;
 always_ff @(posedge arst or posedge clk) if (arst) q <= 0; else q <= dq;
 always_ff @(posedge arst or posedge clk) if (arst) p <= 0; else p <= d ^ (dq & x[0]);
endmodule
