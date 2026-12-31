// apb to register bank with enum fsm, array of structs
package rp; typedef enum logic [1:0] {IDLE, SETUP, ACC='h3} st_e; typedef struct packed {logic [3:0] rsv; logic irq; logic [2:0] mode;} ctl_t; typedef union packed {ctl_t c; logic [7:0] raw;} ctl_u; endpackage
module t (input logic pclk, presetn, psel, penable, pwrite, input logic [4:0] paddr, input logic [7:0] pwdata, output logic [7:0] prdata, output logic pready, pslverr, output logic irq);
  import rp::*; ctl_u r[4]; st_e st, nx; logic [7:0] cnt[4]; logic [3:0] hit;
  always_comb begin nx = st; unique0 case (st) IDLE: if (psel) nx = SETUP; SETUP: if (penable) nx = ACC; ACC: nx = IDLE; endcase end
  assign pready = st==ACC, pslverr = pready && paddr > 5'h17;
  always_ff @(posedge pclk, negedge presetn) if (!presetn) st <= IDLE; else st <= nx;
  for (genvar i=0;i<4;i++) begin : ch assign hit[i] = r[i].c.irq && cnt[i]==8'hff;
    always_ff @(posedge pclk, negedge presetn) if (!presetn) begin r[i] <= '0; cnt[i] <= 8'(i*16); end else begin
      case (r[i].c.mode) 3'd0:; 3'd1: cnt[i] <= cnt[i] + 1; 3'd2: cnt[i] <= cnt[i] + 8'd16; 3'd3: cnt[i] <= {cnt[i][6:0], cnt[i][7]}; default: cnt[i] <= cnt[i] - 1'b1; endcase
      if (pready && pwrite && paddr[4:3]=='0 && paddr[2:1]==2'(i)) if (paddr[0]) cnt[i] <= pwdata; else r[i].raw <= pwdata; end end
  always_comb case (paddr) inside [5'h0:5'h7]: prdata = paddr[0] ? cnt[paddr[2:1]] : r[paddr[2:1]].raw; 5'b01???: prdata = {4'h0,hit}; [16:23]: prdata = {5'(st), paddr[2:0]}; default: prdata = 8'hee; endcase
  assign irq = |hit;
endmodule
//CLK=pclk=2
