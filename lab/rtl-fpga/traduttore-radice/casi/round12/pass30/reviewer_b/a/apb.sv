// t - clk=2
package p; typedef enum logic [1:0] {IDLE, SETUP, ACCESS, DONE} st_e; typedef struct packed {logic [11:0] addr; logic write; logic [3:0][7:0] data; logic [3:0] strb;} req_t; localparam int N=4; localparam logic [N-1:0][11:0] BASE = '{12'hC00,12'h800,12'h400,12'h000}; endpackage
interface apb_if(input logic clk); import p::*; logic [11:0] paddr; logic pwrite, penable; logic [N-1:0] psel; logic [31:0] pwdata, prdata; logic [3:0] pstrb; logic pready; modport m(output paddr,pwrite,penable,psel,pwdata,pstrb, input prdata,pready, clk); modport s(input paddr,pwrite,penable,psel,pwdata,pstrb,clk, output prdata,pready); endinterface
module mst import p::*;(apb_if.m b, input rst_n, input logic v, input req_t r, output logic rdy, output logic [31:0] rdata, output st_e st);
 st_e n; req_t h; always_comb begin n=st; unique case(st) IDLE: if(v) n=SETUP; SETUP: n=ACCESS; ACCESS: if(b.pready) n=DONE; DONE: n = v?SETUP:IDLE; endcase end
 always_ff @(posedge b.clk or negedge rst_n) if(!rst_n) begin st<=IDLE; h<='0; rdata<='0; end else begin st<=n; if(v&&rdy) h<=r; if(st==ACCESS&&b.pready&&!h.write) rdata<=b.prdata; end
 assign rdy = st inside {IDLE,DONE}; assign b.paddr=h.addr, b.pwrite=h.write, b.pwdata=h.data, b.pstrb=h.strb, b.penable = st==ACCESS;
 always_comb for(int i=0;i<N;i++) b.psel[i] = (st inside {SETUP,ACCESS}) && h.addr[11:10]==BASE[i][11:10];
endmodule
module slv import p::*; #(parameter int ID=0)(apb_if.s b, input rst_n);
 logic [31:0] m[4]; logic [1:0] w; always_ff @(posedge b.clk or negedge rst_n) if(!rst_n) begin w<=0; foreach(m[i]) m[i]<=32'(i*ID); end else begin if(b.psel[ID]&&!b.penable) w<=2'(ID); else if(w!=0) w<=w-1; if(b.psel[ID]&&b.penable&&b.pready&&b.pwrite) for(int i=0;i<4;i++) if(b.pstrb[i]) m[b.paddr[3:2]][8*i+:8]<=b.pwdata[8*i+:8]; end
 logic rd; assign rd=w==0;
endmodule
module t import p::*;(input clk, rst_n, input v, input req_t r, output logic rdy, output logic [31:0] rdata, output logic [1:0] st);
 apb_if b(clk); mst m(.b(b.m),.rst_n,.v,.r,.rdy,.rdata,.st); logic [31:0] q[N]; logic [N-1:0] y;
 for(genvar g=0;g<N;g++) begin:s slv #(.ID(g)) u(.b(b.s),.rst_n); assign q[g]=u.m[b.paddr[3:2]]; assign y[g]=u.rd; end
 always_comb begin b.prdata='0; b.pready=0; for(int i=0;i<N;i++) if(b.psel[i]) begin b.prdata|=q[i]; b.pready|=y[i]; end end
endmodule
