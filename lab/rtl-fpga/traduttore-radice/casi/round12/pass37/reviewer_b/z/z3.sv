module z3(input clk,input [1:0] a,b,input [7:0] d,e,input wa,wb,input [1:0] r,c,output logic [7:0] q);
 // 2-D: rows by variable, columns: one fixed, the other variable that may be the same
 logic [7:0] m[4][3]; always_ff @(posedge clk) if(wa) m[a][1]<=d; always_ff @(posedge clk) if(wb) m[b][{1'b0,c[0]}]<=e; always_ff @(posedge clk) q<=m[r][c]; endmodule
