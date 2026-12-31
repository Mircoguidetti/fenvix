module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = ({4'b0, a[3:0]} <-> {4'b0, a[7:4]}) ? 1 : (a[0] -> a[1]);
endmodule
