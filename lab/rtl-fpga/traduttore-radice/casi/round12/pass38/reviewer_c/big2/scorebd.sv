module scorebd #(parameter N=64)(input logic clk, rst_n, iss, input logic [5:0] rd, rs1, rs2, input logic [3:0] wb, input logic [3:0][5:0] wbr, input logic flush, output logic stall, output logic [6:0] busy_n);
  logic [N-1:0] b, n; always_comb begin n = b; for (int i=0;i<4;i++) if (wb[i]) n[wbr[i]] = 1'b0; if (iss && !stall) n[rd] = 1'b1; n[0] = 1'b0; if (flush) n = '0; end assign stall = b[rs1] | b[rs2] | b[rd]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) b <= '0; else b <= n; assign busy_n = 7'($countones(b));
endmodule
