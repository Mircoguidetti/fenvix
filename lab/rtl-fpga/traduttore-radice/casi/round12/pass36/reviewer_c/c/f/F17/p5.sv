module t(input logic [15:0] r, output logic [15:0] g); logic [16:0] b; assign b[0] = 0; for (genvar i=0;i<16;i++) begin assign g[i] = r[i] & ~b[i]; assign b[i+1] = b[i] | r[i]; end endmodule
