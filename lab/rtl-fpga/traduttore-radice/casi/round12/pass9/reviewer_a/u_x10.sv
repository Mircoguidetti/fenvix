module t(input clk, input [8:0] c, output logic [8:0] r); assign r[8] = ^c; always @* begin r[7:0] = 0; if (r[8]) r[7:0] = 8'h5a; end endmodule
