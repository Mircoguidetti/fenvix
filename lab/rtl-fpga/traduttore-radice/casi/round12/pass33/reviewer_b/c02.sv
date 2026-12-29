module t(input clk, input arst, input srst_n, input set, input [2:0] cmd, input [15:0] d, output reg [15:0] q, output reg [3:0] st, output reg z);
  localparam [3:0] S0 = 4'b0001, S1 = 4'b0010, S2 = 4'b0100, S3 = 4'b1000; reg [3:0] nx;
  always @(*) begin nx = 4'b0; case (1'b1) st[0]: nx = cmd[0] ? S1 : S0; st[1]: if (cmd[1]) nx = S2; else nx = S1; st[2]: begin if (cmd == 3'd5) nx = S3; else if (cmd == 3'd2) nx = S0; else nx = st; end st[3]: nx = |cmd ? S0 : S3; default: nx = S0; endcase end
  always @(posedge clk or posedge arst or posedge set) if (arst) begin st <= S0; q <= 0; end else if (set) begin st <= S2; q <= '1; end else if (!srst_n) st <= S0; else begin st <= nx; casez ({cmd, st}) 7'b1??_???1: q <= q + d; 7'b?1?_??1?: q <= q - d; 7'b??1_?1??: {q[0], q[15:1]} <= q; default: q <= q ^ d; endcase end
  always @(negedge clk) z <= q == 0 || &q[7:0];
endmodule
