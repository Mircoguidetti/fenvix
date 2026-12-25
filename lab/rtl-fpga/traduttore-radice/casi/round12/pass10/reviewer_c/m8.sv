module m8(input clk, input signed [3:0] i, input signed [3:0] j, output logic [7:0] y);
 wire signed [31:0] n = {i, 28'd0};
 always_ff @(posedge clk)
  case (i[1:0])
   0: if (j > 2) y <= 8'(($signed({i, 28'd0}) / 32'(j)) >>> 24); else y <= 8'(($signed({i, 28'd0}) / 32'(j)) >>> 25);
   1: if (j[0]) y <= {i, j} ^ 8'h3c; else y <= {j, i} + 8'd9;
   2: if (j < i) y <= {i, j} * 8'd7; else y <= {j, i} - 8'd21;
   default: if (j[1] ^ i[3]) y <= {i, ~j} | 8'h11; else y <= {~j, i} & 8'hd7;
  endcase
endmodule
