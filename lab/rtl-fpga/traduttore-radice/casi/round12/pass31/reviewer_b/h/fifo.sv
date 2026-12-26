module fifo #(parameter W=11, D=5)(input clk, input rst_n, input push, input pop, input [W-1:0] din, output logic [W-1:0] dout, output full, output empty, output [$clog2(D):0] level);
  localparam A=$clog2(D);
  logic [W-1:0] mem[D]; logic [A-1:0] wp, rp; logic [A:0] cnt;
  assign full = cnt==D; assign empty = cnt==0; assign level=cnt;
  function automatic [A-1:0] nxt(input [A-1:0] p); return (p==D-1)? '0 : p+1'b1; endfunction
  wire dopush = push & (~full | pop); wire dopop = pop & ~empty;
  always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin wp<='0; rp<='0; cnt<='0; end
   else begin if(dopush) wp<=nxt(wp); if(dopop) rp<=nxt(rp); case({dopush,dopop}) 2'b10: cnt<=cnt+1; 2'b01: cnt<=cnt-1; default:; endcase end
  always_ff @(posedge clk) if(dopush) mem[wp]<=din;
  always_comb dout = empty ? '0 : (rp<D ? mem[rp] : '0);
endmodule
