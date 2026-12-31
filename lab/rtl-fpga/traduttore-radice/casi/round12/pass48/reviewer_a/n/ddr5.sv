module t(input logic z, a, d, input logic [3:0] x, output logic q); logic p, dq; assign dq = z ? p : d;
 always_ff @(posedge a or posedge z) if (a) q <= 0; else q <= dq;
 always_ff @(posedge a or posedge z) if (a) p <= 0; else p <= d ^ (dq & x[0]);
endmodule
