module t(input clk, input [7:0] a, output logic [7:0] y);
 (* full_case, parallel_case *) always @(posedge clk) case (a[1:0]) 0: y<=1; 1: y<=2; 2: y<=a; endcase
endmodule
