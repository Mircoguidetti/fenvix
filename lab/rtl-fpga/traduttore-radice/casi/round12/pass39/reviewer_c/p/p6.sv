module p6(input clk, input [9:0] a, output logic signed [15:0] s);
 function automatic logic signed [15:0] sn(int i); int x,x2,t; x=i*201/256; x2=x*x/1024; t=x-(x*x2/1024)/6+((x*x2/1024)*x2/1024)/120; return 16'(t); endfunction logic signed [15:0] rom [1024]; initial for (int i=0;i<1024;i++) rom[i]=sn(i); always_ff @(posedge clk) s<=rom[a]; endmodule
