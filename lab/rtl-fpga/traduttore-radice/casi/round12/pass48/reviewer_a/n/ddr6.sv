module t(input logic a, z, d, input logic [3:0] x, output logic q); logic p, dq; assign dq = a ? p : d;
 always_ff @(posedge z or posedge a) if (z) q <= 0; else q <= dq;
 always_ff @(posedge z or posedge a) if (z) p <= 0; else p <= d ^ (dq & x[0]);
endmodule
