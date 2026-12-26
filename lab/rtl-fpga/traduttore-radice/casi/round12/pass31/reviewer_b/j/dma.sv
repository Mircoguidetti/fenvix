module dma(input clk, input rst, input go, input [31:0] sa, da, input [15:0] n, input rdy, input [31:0] rd, output logic [31:0] ad, output logic we, output logic [31:0] wd, output logic done, output logic err);
 enum logic [1:0] {I,R,W,D} s; logic [31:0] src,dst; logic [15:0] left; logic [31:0] h; 
 always_ff @(posedge clk) if(rst) begin s<=I; done<=0; end else begin done<=0; case(s) I: if(go) begin src<=sa; dst<=da; left<=n; s<= n==0?D:R; end R: if(rdy) begin h<=rd; src<=src+4; s<=W; end W: if(rdy) begin dst<=dst+4; left<=left-1; s<= left==1?D:R; end D: begin done<=1; s<=I; end endcase end
 assign we = s==W; assign ad = we?dst:src; assign wd=h; assign err = (src+32'(left)*4) > 32'hffff_0000 || src[31:12]!=dst[31:12] && src+4==dst;
endmodule
