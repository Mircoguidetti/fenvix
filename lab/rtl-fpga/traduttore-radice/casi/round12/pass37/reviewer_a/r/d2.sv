module d2(input logic clk,rst_n, input logic d, output logic [7:0] q, output logic v);
 logic p,n; logic [2:0] c; always_ff @(posedge clk) p<=d; always_ff @(negedge clk or negedge rst_n) if(!rst_n) n<=0; else n<=d; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin q<='0; c<=0; end else begin q<={q[5:0],p,n}; c<=c+1; end assign v=c[1:0]==3&&!clk;
endmodule
