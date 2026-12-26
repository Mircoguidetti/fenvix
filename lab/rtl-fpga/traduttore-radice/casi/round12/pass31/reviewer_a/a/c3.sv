module t(input clk, input [7:0] a, output logic [7:0] y1, y2, y3, y4);
  if ($bits(a) / -2 < 0) assign y1 = a; else assign y1 = ~a;
  localparam int L = 8;
  case (-L / 2) 32'd2147483644: assign y2 = a; -4: assign y2 = a + 1; default: assign y2 = ~a; endcase
  case (-L % 3) 32'd0: assign y3 = a; 32'hfffffffe: assign y3 = a + 1; default: assign y3 = ~a; endcase
  case (-L >>> 1) 32'd0: assign y4 = a; 32'hfffffffc: assign y4 = a + 1; default: assign y4 = ~a; endcase
endmodule
