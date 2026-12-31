// single-cycle RISC-V-like core with small memories
module d02(input clk, input rst, input iw, input [4:0] ia, input [31:0] id, output [31:0] pco, output reg [31:0] a0, output reg [31:0] dmo, input [3:0] da);
  reg [31:0] im [0:31], dm [0:15], x [1:31]; reg [31:0] pc; wire [31:0] i = im[pc[6:2]];
  wire [6:0] op = i[6:0]; wire [4:0] rd = i[11:7], r1 = i[19:15], r2 = i[24:20]; wire [2:0] f3 = i[14:12];
  wire [31:0] a = r1 == 0 ? 0 : x[r1], b = r2 == 0 ? 0 : x[r2];
  wire [31:0] ii = {{20{i[31]}}, i[31:20]}, is = {{20{i[31]}}, i[31:25], i[11:7]}, ib = {{20{i[31]}}, i[7], i[30:25], i[11:8], 1'b0}, iu = {i[31:12], 12'b0}, ij = {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0};
  wire alui = op == 7'h13, alur = op == 7'h33, ld = op == 7'h03, stx = op == 7'h23, br = op == 7'h63, jal = op == 7'h6f, jalr = op == 7'h67, lui = op == 7'h37, aui = op == 7'h17;
  wire [31:0] y = alur ? b : ii; reg [31:0] r;
  always @* case (f3) 0: r = alur && i[30] ? a - y : a + y; 1: r = a << y[4:0]; 2: r = {31'b0, $signed(a) < $signed(y)}; 3: r = {31'b0, a < y}; 4: r = a ^ y; 5: r = i[30] ? $signed(a) >>> y[4:0] : a >> y[4:0]; 6: r = a | y; 7: r = a & y; endcase
  reg t; always @* begin case (f3[2:1]) 2'b00: t = a == b; 2'b10: t = $signed(a) < $signed(b); 2'b11: t = a < b; default: t = 0; endcase t = t ^ f3[0]; end
  wire [31:0] ea = a + (stx ? is : ii); wire [31:0] w = dm[ea[5:2]]; reg [31:0] l;
  always @* case (f3) 0: l = {{24{w[8*ea[1:0]+7]}}, w[8*ea[1:0] +: 8]}; 1: l = {{16{w[16*ea[1]+15]}}, w[16*ea[1] +: 16]}; 4: l = {24'b0, w[8*ea[1:0] +: 8]}; 5: l = {16'b0, w[16*ea[1] +: 16]}; default: l = w; endcase
  wire [31:0] np = jal ? pc + ij : jalr ? (a + ii) & ~32'd1 : br && t ? pc + ib : pc + 4;
  integer k;
  always @(posedge clk) begin if (iw) im[ia] <= id; dmo <= dm[da];
    if (rst) pc <= 0; else begin pc <= np; if (rd != 0 && !(stx | br)) x[rd] <= lui ? iu : aui ? pc + iu : jal | jalr ? pc + 4 : ld ? l : r;
      if (stx) for (k = 0; k < 4; k = k + 1) if (f3 == 2 || f3 == 1 && k[1] == ea[1] || f3 == 0 && k[1:0] == ea[1:0]) dm[ea[5:2]][8*k +: 8] <= f3 == 2 ? b[8*k +: 8] : f3 == 1 ? b[8*(k%2) +: 8] : b[7:0]; end
    a0 <= x[10]; end
  assign pco = pc;
endmodule
