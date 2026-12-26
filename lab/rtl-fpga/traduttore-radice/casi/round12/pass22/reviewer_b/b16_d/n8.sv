module c #(parameter [31:0] MASK=32'h000000ff)(output [31:0] o); assign o=MASK; endmodule
module t(input clk, output [31:0] y,e); localparam signed [7:0] A=-1; c #(.MASK(A)) u(y); assign e=-1; endmodule
