module t(input clk, input [7:0] a, input [2:0] s, output logic [7:0] y, output logic v);
 always_comb begin y='0; v=0; casez (a) 8'b1???????: y=1; 8'b01??????: begin y=2; v=1; end 8'b001?????, 8'b0001????: y=8'(s); default: if (s inside {[2:4],7}) y=a; else v=1; endcase end
endmodule
