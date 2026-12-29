module dma(input logic clk, rst_n, start, input logic [31:0] src, dst, input logic [15:0] len, input logic [7:0] sstride, output logic arv, output logic [31:0] araddr, output logic [7:0] arlen, input logic arr, input logic rv, input logic [63:0] rd, input logic rl, output logic rr, output logic wv, output logic [63:0] wd, output logic [7:0] wstrb, output logic [31:0] waddr, input logic wr, output logic busy, done);
  typedef enum logic [2:0] {S_IDLE='h1, S_AR='h2, S_DATA='h4} st_e; st_e st, st_n;
  logic [15:0] left; logic [31:0] s_q, d_q; logic [12:0] to4k; logic [15:0] burst; logic [2:0] off;
  assign to4k = 13'h1000 - {1'b0, s_q[11:0]};
  always_comb begin burst = left; if (burst > 16'(to4k)) burst = 16'(to4k); if (burst > 16'd128) burst = 16'd128; end
  assign arv = st == S_AR; assign araddr = {s_q[31:3],3'b0}; assign arlen = 8'(((burst + 16'(s_q[2:0]) + 16'd7) >> 3) - 1);
  assign busy = !(st inside {S_IDLE}); assign rr = st == S_DATA && wr; assign wv = st == S_DATA && rv;
  assign off = d_q[2:0]; assign wd = (rd >> {off,3'b0}) | (rd << (7'd64 - {1'b0,off,3'b0})); assign waddr = {d_q[31:3],3'b000};
  always_comb for (int i=0;i<8;i++) wstrb[i] = (i >= off) && (16'(i) < 16'(off) + left);
  always_comb begin st_n = st; unique case (st) S_IDLE: if (start && len != 0) st_n = S_AR; S_AR: if (arr) st_n = S_DATA; S_DATA: if (rv & wr & rl) st_n = (left <= 16'd8) ? S_IDLE : S_AR; default: st_n = S_IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S_IDLE; left<=0; s_q<=0; d_q<=0; done<=0; end else begin
    st <= st_n; done <= 1'b0;
    if (st==S_IDLE && start) begin left<=len; s_q<=src; d_q<=dst; end
    if (st==S_DATA && rv && wr) begin left <= left > 8 ? left - 16'd8 : '0; s_q <= s_q + 32'd8 + (rl ? 32'(signed'(sstride)) : 0); d_q <= d_q + 8; if (left <= 8 && rl) done <= 1; end
  end
endmodule
