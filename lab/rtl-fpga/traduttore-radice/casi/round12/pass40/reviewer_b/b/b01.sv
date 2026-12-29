// AXI-stream skid buffer + fifo with struct, interface
interface st_if #(parameter W=8)(input logic clk); logic v; logic r; logic [W-1:0] d; logic [W/8-1:0] k; logic last;
 modport src(output v,d,k,last, input r); modport dst(input v,d,k,last, output r);
 function automatic logic fire(); return v & r; endfunction endinterface
module skid #(parameter W=8)(input logic clk, rst_n, st_if.dst s, st_if.src m);
 typedef struct packed {logic [W-1:0] d; logic [W/8-1:0] k; logic last;} b_t; b_t hold, cur; logic full;
 assign cur = '{d:s.d,k:s.k,last:s.last}; assign s.r = !full; assign m.v = s.v | full; assign {m.d,m.k,m.last} = full ? hold : cur;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) full<=0; else if (full) full <= !m.r; else if (s.v && !m.r) begin full<=1; hold<=cur; end
endmodule
module fif #(parameter W=8, D=5)(input logic clk, rst_n, st_if.dst s, st_if.src m, output logic [$clog2(D+1)-1:0] lev);
 logic [W+W/8:0] mem [D]; logic [$clog2(D)-1:0] wp, rp; wire push = s.v & s.r, pop = m.v & m.r;
 assign s.r = lev < D; assign m.v = lev != 0; assign {m.d,m.k,m.last} = mem[rp];
 function automatic logic [$clog2(D)-1:0] nx(input logic [$clog2(D)-1:0] p); return p == D-1 ? '0 : p+1'b1; endfunction
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin wp<='0;rp<='0;lev<='0; end else begin if(push) begin mem[wp]<={s.d,s.k,s.last}; wp<=nx(wp); end if(pop) rp<=nx(rp); lev <= lev + push - pop; end
endmodule
module b01(input logic clk, rst_n, input logic v, input logic [15:0] d, input logic [1:0] k, input logic last, output logic r, output logic ov, output logic [15:0] od, output logic [1:0] ok, output logic ol, input logic rdy, output logic [2:0] lev, output logic [7:0] beats);
 st_if #(16) a(clk), b(clk), c(clk);
 assign a.v=v; assign a.d=d; assign a.k=k; assign a.last=last; assign r=a.r; assign ov=c.v; assign od=c.d; assign ok=c.k; assign ol=c.last; assign c.r=rdy;
 skid #(16) u0(.clk,.rst_n,.s(a),.m(b)); fif #(16,5) u1(.clk,.rst_n,.s(b),.m(c),.lev);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) beats<=0; else if (c.v & c.r & c.last) beats<=beats+1;
endmodule
