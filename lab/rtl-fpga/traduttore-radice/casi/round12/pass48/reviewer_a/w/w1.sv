module t(input logic clk, rst, input logic [7:0] a, output logic [7:0] y);
always_ff @(posedge clk) begin y <= a; if (rst) $display("café ²âÊÔ"); end
endmodule
