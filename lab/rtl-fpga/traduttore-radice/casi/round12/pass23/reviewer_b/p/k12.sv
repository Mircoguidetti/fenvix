module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic signed [7:0] C[4]='{-1,2,-3,4}; logic signed [15:0] s; always_comb begin s=0; for(int k=0;k<4;k++) s+=C[k]*$signed({1'b0,b[k*2+:2]}); end assign y=s; assign r=64'(-$signed({30'd0,b[1:0]})+2*$signed({30'd0,b[3:2]})-3*$signed({30'd0,b[5:4]})+4*$signed({30'd0,b[7:6]}));

endmodule
