// struct arrays through ports, 2 write ports to the same memory from two processes, disjoint banks by address bit
module z1b(input clk,input [4:0] a,b,input [15:0] d,e,input wa,wb,input [5:0] r,output logic [15:0] q,output logic [15:0] o);
 logic [15:0] m[64]; always_ff @(posedge clk) if(wa) m[{a,1'b0}]<=d; always_ff @(posedge clk) if(wb) m[{b,1'b1}]<=e; always_ff @(posedge clk) q<=m[r]; logic [15:0] t[4][3];
 always_ff @(posedge clk) if(wa) t[a[1:0]][a[4:3]%3]<=d; for(genvar g=0;g<3;g++) always_ff @(posedge clk) o[g*4+:4]<=t[b[1:0]][g][3:0]; 
endmodule
