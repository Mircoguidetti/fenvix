module apb_uart #(parameter int DEPTH=4)(input logic pclk, presetn, psel, penable, pwrite, input logic [7:0] paddr, input logic [31:0] pwdata, output logic [31:0] prdata, output logic pready, pslverr, output logic txd, input logic rxd, output logic irq);
  typedef enum logic [1:0] {IDLE, START, DATA, STOP} st_t;
  typedef struct packed { logic en; logic par; logic [1:0] stopb; logic [11:0] div; } ctrl_t;
  ctrl_t ctrl; st_t ts, rs; logic [7:0] fifo[DEPTH]; logic [$clog2(DEPTH):0] wp, rp; logic [11:0] cnt; logic [2:0] bitn; logic [7:0] sh;
  wire full = (wp[$clog2(DEPTH)] != rp[$clog2(DEPTH)]) && wp[$clog2(DEPTH)-1:0]==rp[$clog2(DEPTH)-1:0]; wire empty = wp==rp;
  wire acc = psel & penable; assign pready = 1'b1; assign pslverr = acc && !(paddr inside {8'h00,8'h04,8'h08,[8'h10:8'h1f]});
  always_ff @(posedge pclk or negedge presetn) if(!presetn) begin ctrl <= '{en:0,par:0,stopb:1,div:12'd3}; wp<='0; end
    else if (acc && pwrite) unique case (paddr[7:2]) 0: ctrl <= ctrl_t'(pwdata[15:0]); 1: if(!full) begin fifo[wp[$clog2(DEPTH)-1:0]] <= pwdata[7:0]; wp<=wp+1'b1; end default: ; endcase
  always_ff @(posedge pclk or negedge presetn) if(!presetn) begin ts<=IDLE; rp<='0; cnt<='0; bitn<='0; sh<='0; txd<=1'b1; end
    else begin if (cnt!=0) cnt<=cnt-1; else case(ts) IDLE: if(ctrl.en && !empty) begin sh<=fifo[rp[$clog2(DEPTH)-1:0]]; rp<=rp+1; ts<=START; txd<=0; cnt<=ctrl.div; end
      START: begin ts<=DATA; txd<=sh[0]; bitn<=0; cnt<=ctrl.div; end DATA: begin cnt<=ctrl.div; if(bitn==7) begin ts<=STOP; txd<=1; end else begin bitn<=bitn+1; txd<=sh[bitn+1]; end end
      STOP: if (ctrl.stopb[0]) ts<=IDLE; else ts<=st_t'(ctrl.stopb); endcase end
  always_comb begin prdata='0; case(1'b1) paddr==8'h00: prdata=32'(ctrl); paddr==8'h04: prdata={24'b0,sh}; paddr==8'h08: prdata={ts,26'b0,full,empty,rxd,txd}; default: prdata=32'hdeadbeef; endcase end
  assign irq = empty & ctrl.par;
endmodule
