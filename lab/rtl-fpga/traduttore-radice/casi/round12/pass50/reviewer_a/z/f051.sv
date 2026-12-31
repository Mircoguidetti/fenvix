module t(input clk, input [7:0] a, output logic [7:0] y);
 property p; @(posedge clk) a[0] |-> ##1 a[1]; endproperty assert property (p) else $error("no"); cover property (@(posedge clk) a[1]); assign y=a;
endmodule
