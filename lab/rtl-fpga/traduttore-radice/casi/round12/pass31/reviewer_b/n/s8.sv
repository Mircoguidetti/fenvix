module s8(input clk, input rst_n, input [2:0] op, input [7:0] a,b, output logic [7:0] y, output logic c, output logic v);
 logic [8:0] r; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin y=0; c=0; v=0; r=0; end else begin case(op) 0:r=a+b; 1:r=a-b; 2:r={1'b0,a&b}; 3:r={1'b0,a|b}; 4:r={a,1'b0}; 5:r={a[0],1'b0,a[7:1]}; 6:r={1'b0,a}; 7:r={1'b0,b}; endcase c=r[8]; if(op[2:1]==0) v=(a[7]^r[7])&(op[0]^~(a[7]^b[7])); y=r[7:0]; end
endmodule
