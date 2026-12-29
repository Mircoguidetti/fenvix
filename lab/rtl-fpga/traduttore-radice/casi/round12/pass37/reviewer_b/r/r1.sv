// Chisel/firtool style
`ifndef RANDOMIZE
`endif
module mem_16x64(input [3:0] R0_addr,input R0_en,R0_clk,output [63:0] R0_data,input [3:0] W0_addr,input W0_en,W0_clk,input [63:0] W0_data,input [7:0] W0_mask);
 reg [63:0] Memory[0:15]; reg _R0_en_d0; reg [3:0] _R0_addr_d0; always @(posedge R0_clk) begin _R0_en_d0<=R0_en; _R0_addr_d0<=R0_addr; end
 always @(posedge W0_clk) begin if(W0_en&W0_mask[0]) Memory[W0_addr][32'h0+:8]<=W0_data[7:0]; if(W0_en&W0_mask[1]) Memory[W0_addr][32'h8+:8]<=W0_data[15:8]; if(W0_en&W0_mask[7]) Memory[W0_addr][32'h38+:8]<=W0_data[63:56]; end
 assign R0_data=_R0_en_d0?Memory[_R0_addr_d0]:64'bx;
endmodule
module r1(input clock,reset,input io_in_valid,output io_in_ready,input [63:0] io_in_bits,output io_out_valid,input io_out_ready,output [63:0] io_out_bits,input [1:0] io_op);
 reg [3:0] wrap,wrap_1; reg maybe_full; reg [1:0] state; reg [15:0] cnt_0,cnt_1,cnt_2,cnt_3; wire ptr_match=wrap==wrap_1; wire empty=ptr_match&~maybe_full; wire full=ptr_match&maybe_full; wire do_enq=~full&io_in_valid; wire do_deq=~empty&io_out_ready; wire [63:0] _r;
 wire [3:0][15:0] _GEN={{cnt_3},{cnt_2},{cnt_1},{cnt_0}}; wire [15:0] _T=_GEN[io_op]; wire [3:0][1:0] _N='{2'h0,2'h3,2'h2,(do_enq?2'h1:2'h0)};
 always @(posedge clock) begin if(reset) begin wrap<=4'h0; wrap_1<=4'h0; maybe_full<=1'h0; state<=2'h0; cnt_0<=0; cnt_1<=0; cnt_2<=0; cnt_3<=0; end else begin if(do_enq) wrap<=wrap+4'h1; if(do_deq) wrap_1<=wrap_1+4'h1; if(do_enq!=do_deq) maybe_full<=do_enq; state<=_N[state]; if(do_enq&&io_op==2'h0) cnt_0<=_T+16'h1; if(do_enq&&io_op==2'h1) cnt_1<=_T+16'h1; if(do_enq&&(&io_op)) cnt_3<=_T-16'h1; end end
 mem_16x64 ram(.R0_addr(do_deq?wrap_1+4'h1:wrap_1),.R0_en(1'h1),.R0_clk(clock),.R0_data(_r),.W0_addr(wrap),.W0_en(do_enq),.W0_clk(clock),.W0_data(io_in_bits),.W0_mask({8{~(&state)}})); assign io_in_ready=~full; assign io_out_valid=~empty; assign io_out_bits=_r^{4{_T}};
`ifndef SYNTHESIS
 always @(posedge clock) if(~reset&~(~full|io_in_bits!=64'h1234)) begin $fwrite(32'h80000002,"Assertion failed\n"); end
`endif
endmodule
