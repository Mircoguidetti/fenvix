module pa(input clk, input [7:0] v, output logic [31:0] y0, y1);
localparam P = 0;
assign y0 = P ? v[9:4] : 5;
assign y1 = P == 1 ? v[9:4] : 5;
endmodule
