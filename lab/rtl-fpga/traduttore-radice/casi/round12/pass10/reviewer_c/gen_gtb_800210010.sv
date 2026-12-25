module gtb_800210010(input clk, input signed [3:0] i, input [3:0] j, input signed [2:0] k, output logic [15:0] y0, y1, y2);
 always_ff @(posedge clk) case (j[1:0])
  0: if (j > 2) y0 <= 16'((($signed({i, 28'd0}) / 32'($signed(4'd1))) / (k == 3 ? 32'($signed({i, 4'd0})) : 32'($signed({i, j})))) >> 23); else y0 <= 16'((32'($signed(i[1:0])) % 32'($signed({i, 4'd0}))) >> 23);
  1: if (j[0]) y0 <= {i, j, i, j} ^ 16'h3c; else y0 <= {j, i, 8'd9};
  2: y0 <= 16'(((i < j ? 32'($signed(i + j)) : 32'($signed(k))) | 32'($unsigned({j, 28'd0}) < 32'($signed(i[1:0])))) >> 23);
  default: if (j[1] ^ i[3]) y0 <= {8'd3, i, ~j} | 16'h11; else y0 <= {~j, i} & 16'hd7;
 endcase
 always_ff @(posedge clk) case (i[1:0])
  0: if (j > 2) y1 <= 16'((((65'($signed(j)) ^ 65'($signed(4'd8))) / (65'($signed({i, 4'd0})) ** 65'($signed(j)))) << k) >>> 49); else y1 <= 16'(($signed(i) < $signed(j) ? (65'($signed(i + j)) / 65'($signed(i[1:0]))) : (65'($signed({j, k})) | 65'($signed(4'd0)))));
  1: if (j[0]) y1 <= {i, j, i, j} ^ 16'h3c; else y1 <= {j, i, 8'd9};
  2: y1 <= 16'(((65'($signed(4'd9)) ** 65'($signed(j))) / 65'($signed(i))));
  default: if (j[1] ^ i[3]) y1 <= {8'd3, i, ~j} | 16'h11; else y1 <= {~j, i} & 16'hd7;
 endcase
 always_ff @(posedge clk) case (k[1:0])
  0: if (j > 2) y2 <= 16'($signed({~j, 28'd0}) >> 23); else y2 <= 16'((32'((32'($signed(4'd11)) ** 32'($unsigned(j))) < $signed({k, 28'd0})) / 32'((-$signed({k, 28'd0})) >= (32'($unsigned(i[1:0])) << i))));
  1: if (j[0]) y2 <= {i, j, i, j} ^ 16'h3c; else y2 <= {j, i, 8'd9};
  2: y2 <= 16'(32'(32'($countones(32'($signed(4'd1)))) == 32'($countones(32'($signed(i[1:0]))))) >>> 16);
  default: if (j[1] ^ i[3]) y2 <= {8'd3, i, ~j} | 16'h11; else y2 <= {~j, i} & 16'hd7;
 endcase
endmodule
