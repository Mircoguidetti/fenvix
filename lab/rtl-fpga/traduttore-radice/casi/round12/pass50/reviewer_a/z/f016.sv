module t(input clk, input [7:0] a, output logic y);
 assign y = a inside {8'b1?0?_??1?, [8'd3:8'd9]};
endmodule
