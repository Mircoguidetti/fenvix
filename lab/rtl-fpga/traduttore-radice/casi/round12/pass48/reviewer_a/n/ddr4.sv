module t(input logic tick, clr, d, input logic [3:0] x, output logic q); logic p, dq; assign dq = tick ? p : d;
 always_ff @(posedge clr or posedge tick) if (clr) q <= 0; else q <= dq;
 always_ff @(posedge clr or posedge tick) if (clr) p <= 0; else p <= d ^ (dq & x[0]);
endmodule
