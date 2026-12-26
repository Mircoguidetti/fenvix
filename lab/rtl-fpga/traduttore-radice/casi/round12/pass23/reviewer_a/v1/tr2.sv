//# tr2
module t(input clk, input [7:0] a, output reg [7:0] o); always @(posedge clk) begin o <= a;
// synthesis translate_off
if (a[0]) o <= 8'h55;
// synthesis translate_on
// pragma translate_off
if (a[1]) o <= 8'h56;
// pragma translate_on
/*verilator translate_off*/
if (a[2]) o <= 8'h57;
/*verilator translate_on*/
end endmodule
