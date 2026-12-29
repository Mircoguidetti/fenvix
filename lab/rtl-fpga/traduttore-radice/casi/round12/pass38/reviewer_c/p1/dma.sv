module dma #(parameter AW=16, DW=64)(input logic clk, rst_n,
  input logic cfg_we, input logic [2:0] cfg_a, input logic [31:0] cfg_d, input logic [3:0] cfg_be, output logic [31:0] cfg_q,
  output logic ar_valid, input logic ar_ready, output logic [AW-1:0] ar_addr, output logic [7:0] ar_len,
  input logic r_valid, output logic r_ready, input logic [DW-1:0] r_data, input logic r_last,
  output logic w_valid, input logic w_ready, output logic [DW-1:0] w_data, output logic [DW/8-1:0] w_strb, output logic irq);
  logic [31:0] regs [8];
  typedef enum logic [1:0] {IDLE, REQ, DATA, DONE} st_e; st_e st, st_n;
  logic [AW-1:0] addr; logic [15:0] left; logic [8:0] beats; logic [2:0] off; logic [2*DW-1:0] sh; 
  wire [15:0] to4k = 16'h1000 - {4'h0, addr[11:0]};
  wire [15:0] want = left < 16'd128 ? left : 16'd128;
  wire [15:0] burst = want < to4k ? want : to4k;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (regs[i]) regs[i] <= '0;
   else begin if (cfg_we) for (int b=0;b<4;b++) if (cfg_be[b]) regs[cfg_a][8*b +: 8] <= cfg_d[8*b +: 8];
     if (st == DONE) regs[3][0] <= 1'b1; if (st==IDLE && regs[2][0]) regs[2][0] <= 1'b0; end
  assign cfg_q = regs[cfg_a]; assign irq = regs[3][0] & regs[2][1];
  always_comb begin st_n = st; case (st) IDLE: if (regs[2][0]) st_n = REQ; REQ: if (left == 0) st_n = DONE; else if (ar_ready) st_n = DATA; DATA: if (r_valid && r_ready && r_last) st_n = REQ; DONE: st_n = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; addr <= 0; left <= 0; beats <= 0; end else begin st <= st_n;
    if (st==IDLE && regs[2][0]) begin addr <= regs[0][AW-1:0]; left <= regs[1][15:0]; end
    if (ar_valid && ar_ready) begin addr <= addr + burst; left <= left - burst; beats <= 9'((burst + 16'(addr[2:0]) + 7) >> 3); end end
  assign ar_valid = st == REQ && left != 0; assign ar_addr = {addr[AW-1:3], 3'b0}; assign ar_len = 8'(((burst + 16'(addr[2:0]) + 16'd7) >> 3) - 1);
  assign off = regs[0][2:0];
  always_ff @(posedge clk) if (r_valid && r_ready) sh <= {r_data, sh[2*DW-1:DW]};
  assign w_data = DW'(sh >> {off, 3'b000}); assign w_strb = r_last ? 8'hff >> (3'd7 - left[2:0]) : '1;
  logic wv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) wv <= 0; else if (r_ready) wv <= r_valid;
  assign w_valid = wv; assign r_ready = (st==DATA) & (!wv | w_ready);
endmodule
