module frame(input clk, rst_n, input v, input [7:0] d, output reg [1:0] st, output reg [7:0] len, output reg sync, output reg bad);
  reg [7:0] p1, p2, p3; always @(posedge clk or negedge rst_n) if(!rst_n) {p1,p2,p3}<=0; else if(v) {p3,p2,p1}<={p2,p1,d};
  always @(posedge clk or negedge rst_n) if(!rst_n) begin st<=0; len<=0; sync<=0; bad<=0; end else begin sync<=0; if(v) case(st) 0: if({p2,p1}==16'h55d5) begin st<=1; sync<=1; end 1: begin len<=d; st<=2; end 2: if(len==0) st<=3; else len<=len-1; 3: begin st<=0; bad<= {p3,p2,p1}!=24'h5a00ff; end endcase end
endmodule
