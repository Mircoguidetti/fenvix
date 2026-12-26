
module tr6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb if(8'({<<{a[7:0]}})>100) y=1; else y=0; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}>100; endmodule 
