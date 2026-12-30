module x29(input logic clk, input logic [7:0] a, output logic [7:0] y); assign y = a inside {[8'd10:$]} ? 8'd1 : a ==? 8'b1?0?_???1 ? 8'd2 : a !==  8'd3;
endmodule
