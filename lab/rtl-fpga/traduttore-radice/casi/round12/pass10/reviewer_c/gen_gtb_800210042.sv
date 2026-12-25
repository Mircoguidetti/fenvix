module gtb_800210042(input clk, input signed [3:0] i, input [3:0] j, input signed [2:0] k, output logic [15:0] y0, y1, y2);
 always_ff @(posedge clk) case (j[1:0])
  0: if (j > 2) y0 <= 16'(64'(~(64'($signed(i[1:0])) / 64'($onehot(64'($signed({j, k}))))))); else y0 <= 16'(((-64'(~64'($signed({j, k})))) ** 64'($unsigned(i))));
  1: if (j[0]) y0 <= {i, j, i, j} ^ 16'h3c; else y0 <= {j, i, 8'd9};
  2: y0 <= 16'(($signed({i, 60'd0}) ** 64'($unsigned(i))));
  default: if (j[1] ^ i[3]) y0 <= {8'd3, i, ~j} | 16'h11; else y0 <= {~j, i} & 16'hd7;
 endcase
 always_comb case (i[1:0])
  0: if (j > 2) y1 = 16'(65'($unsigned(~j)) >> 56); else y1 = 16'((65'($signed({j, k})) + 65'($signed(i))) >>> 49);
  1: if (j[0]) y1 = {i, j, i, j} ^ 16'h3c; else y1 = {j, i, 8'd9};
  2: y1 = 16'((i[0] ? 65'($onehot(65'(65'($signed(4'd6)) < 65'($signed({j, k}))))) : ((65'($signed({i, 4'd0})) / 65'($unsigned({j, k}))) ** 65'($signed(j)))) >>> 49);
  default: if (j[1] ^ i[3]) y1 = {8'd3, i, ~j} | 16'h11; else y1 = {~j, i} & 16'hd7;
 endcase
 always_ff @(posedge clk) case (k[1:0])
  0: if (j > 2) y2 <= 16'((((96'($signed({i, 4'd0})) >> k) ** 96'($signed(k))) >>> k) >>> 80); else y2 <= 16'((96'($signed(i + j)) / $signed({k, 92'd0})) >>> 80);
  1: if (j[0]) y2 <= {i, j, i, j} ^ 16'h3c; else y2 <= {j, i, 8'd9};
  2: y2 <= 16'(((96'($signed({i, 4'd0})) / 96'($signed(4'd2))) / 96'(96'($unsigned({j, k})) == 96'($signed({i, 4'd0})))));
  default: if (j[1] ^ i[3]) y2 <= {8'd3, i, ~j} | 16'h11; else y2 <= {~j, i} & 16'hd7;
 endcase
endmodule
