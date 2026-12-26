module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input int n); logic [7:0] t; t=1; for(int k=0;k<n;k++) t={t[6:0],t[7]^t[5]}; return t; endfunction localparam logic [7:0] T[4]='{f(1),f(8),f(20),f(100)}; logic [7:0] z[4]; always_comb begin logic [7:0] t; t=1; for(int k=0;k<=100;k++) begin if(k==1) z[0]=t; if(k==8) z[1]=t; if (k==20) z[2]=t; if(k==100) z[3]=t; t={t[6:0],t[7]^t[5]}; end end assign y={T[0],T[1],T[2],T[3]}; assign r={z[0],z[1],z[2],z[3]};

endmodule
