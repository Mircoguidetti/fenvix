module axil2(input logic clk, rst_n, input logic awv, wv, arv, input logic [7:0] awa, ara, input logic [31:0] wd, input logic [3:0] ws, output logic [31:0] rd, output logic rv, irq, output logic [1:0] resp);
  typedef enum logic [7:0] {CTRL = 8'h00, CMP = 8'h04, CNT = 8'h08, STAT = 8'h34, SCR = 8'h23} reg_e;
  typedef struct packed {logic [15:0] presc; logic [12:0] rsv; logic ie, os, en;} ctrl_t;
  ctrl_t ctrl; logic [31:0] cmp, cnt, scr; logic [15:0] pc; logic hit;
  function automatic logic [31:0] strb(input logic [31:0] o, n, input logic [3:0] s);
    for (int i = 0; i < 4; i++) strb[8*i +: 8] = s[i] ? n[8*i +: 8] : o[8*i +: 8];
  endfunction
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin ctrl <= '0; cmp <= '1; cnt <= '0; scr <= '0; pc <= '0; hit <= 0; end
    else begin
      if (ctrl.en) begin
        if (pc == ctrl.presc) begin pc <= '0; cnt <= cnt + 1; if (cnt == cmp) begin hit <= 1; if (ctrl.os) ctrl.en <= 0; else cnt <= 0; end end
        else pc <= pc + 1;
      end
      if (awv && wv) case (awa)
        CTRL: ctrl <= strb(ctrl, wd, ws);
        CMP: cmp <= strb(cmp, wd, ws);
        CNT: cnt <= strb(cnt, wd, ws);
        STAT: if (ws[0] && wd[0]) hit <= 0;
        SCR: scr <= strb(scr, wd, ws);
        default: ;
      endcase
    end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {rv, rd, resp} <= '0; else begin
    rv <= arv; resp <= 2'b00;
    if (arv) case (ara) CTRL: rd <= ctrl; CMP: rd <= cmp; CNT: rd <= cnt; STAT: rd <= {31'b0, hit}; SCR: rd <= scr; default: begin rd <= 32'hDEAD_BEEF; resp <= 2'b10; end endcase
  end
  assign irq = hit & ctrl.ie;
endmodule
