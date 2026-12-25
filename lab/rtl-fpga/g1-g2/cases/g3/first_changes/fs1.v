module fs1(input clk, input rst_n, input v, input b, output reg rdy, output reg w);
 reg [1:0] st; reg [1:0] nx;
 always @(posedge clk) if (!rst_n) st<=0; else st<=nx;
 always @* begin nx=st; rdy=0; w=0; case(st) 2'd0: begin rdy=1; if(v) nx=1; end 2'd1: begin w=1; if (b) nx=2; end 2'd2: if (v) nx=0; default: nx=0; endcase end
endmodule
