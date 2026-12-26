// t - clk=2
module t(input clk, rst, push, pop, input [6:0] d, output reg [6:0] top, output full, empty, output reg err);
 parameter D=5; reg [6:0] m[0:D-1]; reg [2:0] sp; assign full=sp==D, empty=sp==0;
 always @(posedge clk) begin err<=0; if(rst) sp<=0; else case({push,pop}) 2'b10: if(full) err<=1; else begin m[sp]<=d; sp<=sp+1; end 2'b01: if(empty) err<=1; else sp<=sp-1; 2'b11: if(!empty) m[sp-1]<=d; else begin m[0]<=d; sp<=1; end endcase top <= empty?7'h7f:m[sp-1]; end
endmodule
