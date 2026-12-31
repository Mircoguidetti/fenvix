// error handling + telemetry: associative style by CAM, saturating event counters with W1C/RO/RW registers by a macro, address map by generate, byte strobes, interrupts with mask, packed struct cast from bus
`define REG_RW(NAME, ADR, RST) logic [31:0] NAME; always_ff @(posedge clk or negedge rst_n) if (!rst_n) NAME <= RST; else if (wen && wadr == ADR) for (int b = 0; b < 4; b++) if (stb[b]) NAME[8*b +: 8] <= wdat[8*b +: 8];
`define REG_W1C(NAME, ADR, SET) logic [31:0] NAME; always_ff @(posedge clk or negedge rst_n) if (!rst_n) NAME <= '0; else NAME <= (NAME & ~((wen && wadr == ADR) ? wdat & {{8{stb[3]}}, {8{stb[2]}}, {8{stb[1]}}, {8{stb[0]}}} : '0)) | (SET);
module f01 #(parameter int E = 8) (input logic clk, rst_n, input logic wen, ren, input logic [7:0] wadr, radr, input logic [31:0] wdat, input logic [3:0] stb, output logic [31:0] rdat, output logic rv, input logic [E-1:0] ev, input logic [E-1:0][3:0] inc, output logic irq, output logic [2:0] md);
  typedef struct packed { logic en; logic [2:0] md; logic [11:0] th; logic [7:0] rsv; logic frz; logic [6:0] sh; } ctl_t; ctl_t c;
  `REG_RW(r_ctl, 8'h00, 32'h8000_0100) `REG_RW(r_msk, 8'h04, '1) `REG_W1C(r_st, 8'h08, 32'(ovf)) `REG_RW(r_scr, 8'h0c, 32'hdead_beef)
  logic [E-1:0] ovf; logic [E-1:0][31:0] cn, sn; assign c = r_ctl, md = c.md;
  for (genvar i = 0; i < E; i++) begin : g
    wire [32:0] nx = {1'b0, cn[i]} + 33'(inc[i] << c.sh[1:0]); assign ovf[i] = c.en & ev[i] & (nx[32] | (nx[31:0] >= {c.th, 20'h0} && cn[i] < {c.th, 20'h0}));
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) cn[i] <= '0; else if (wen && wadr == 8'(8'h40 + 4 * i)) cn[i] <= wdat; else if (c.en && ev[i]) cn[i] <= nx[32] ? '1 : nx[31:0];
    always_ff @(posedge clk) if (!c.frz) sn[i] <= cn[i]; end
  logic [31:0] rm; always_comb begin rm = 32'hbad0_0000 | 32'(radr); unique0 casez (radr) 8'h00: rm = r_ctl; 8'h04: rm = r_msk; 8'h08: rm = r_st; 8'h0c: rm = r_scr; 8'b01??_??00: if (radr[5:2] < E) rm = sn[radr[4:2]]; endcase end
  always_ff @(posedge clk) begin rv <= ren; if (ren) rdat <= rm; end assign irq = |(r_st & r_msk);
endmodule
