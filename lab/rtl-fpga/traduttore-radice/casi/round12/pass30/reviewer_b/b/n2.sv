// t - clk=2
module t(input clk, input [11:0] a, output logic [3:0] s); localparam int N=4; localparam logic [N-1:0][11:0] BASE = '{12'hC00,12'h800,12'h400,12'h000};
 always_comb for(int i=0;i<N;i++) s[i] = a[11:10]==BASE[i][11:10]; endmodule
