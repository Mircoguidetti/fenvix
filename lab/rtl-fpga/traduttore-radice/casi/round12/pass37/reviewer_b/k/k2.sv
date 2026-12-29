module r_(input clk,input [7:0] i[3],input [1:0] s,output logic [7:0] o); always_ff @(posedge clk) o<=i[s]; endmodule
module k2(input clk,input [7:0] a[8],input [1:0] s,output [7:0] o[2],output [7:0] p);
 logic [7:0] m[2][4]; always_ff @(posedge clk) for(int i=0;i<8;i++) m[i/4][i%4]<=a[i]; for(genvar g=0;g<2;g++) begin:x r_ u(clk,m[g][1:3],s,o[g]); end localparam g_=2; r_ v(clk,a[g_+:3],s,p);
endmodule
