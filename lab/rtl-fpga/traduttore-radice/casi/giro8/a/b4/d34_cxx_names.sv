module d34_cxx_names(input clk, input [7:0] a, output reg [7:0] q); reg [7:0] float, volatile, template, this_, main; always @(posedge clk) begin float <= a; volatile <= float + 1; template <= volatile; main <= template ^ a; q <= main; end
endmodule
