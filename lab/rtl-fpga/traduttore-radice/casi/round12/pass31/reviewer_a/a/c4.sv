module t(input clk, input [7:0] a, output logic [7:0] y1, y2);
  localparam int L = 8;
  localparam logic signed [3:0] S = -3;
  case (S * 2) 4'd10: assign y1 = a; -6: assign y1 = a + 1; default: assign y1 = ~a; endcase
  case (S) 4'd13: assign y2 = a; 32'd13: assign y2 = a+2; -3: assign y2 = a + 1; default: assign y2 = ~a; endcase
endmodule
