module t(input logic [7:0] r, output logic [7:0] g); logic [8:0] b; assign b[0] = 0; for (genvar i=0;i<8;i++) begin assign g[i] = r[i] & ~b[i]; assign b[i+1] = b[i] | r[i]; end endmodule
