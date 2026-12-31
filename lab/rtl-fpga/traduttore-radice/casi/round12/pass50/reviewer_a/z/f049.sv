module t(input clk, input [7:0] a, output logic [7:0] y);
 initial begin $display("x  y"); if ($test$plusargs("Q")) $finish; end assign y = a;
endmodule
