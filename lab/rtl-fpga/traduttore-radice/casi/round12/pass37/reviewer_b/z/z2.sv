module z2(input clk,input [2:0] a,b,input [7:0] d,e,input wa,wb,input [2:0] r,output logic [7:0] q);
 // two processes may write the same word: race, a NOTE is needed
 logic [7:0] m[8]; always_ff @(posedge clk) if(wa) m[a]<=d; always_ff @(posedge clk) if(wb) m[{b[2:1],1'b1}]<=e; always_ff @(posedge clk) q<=m[r]; endmodule
