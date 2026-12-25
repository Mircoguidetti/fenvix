module gtb_800210012(input clk, input signed [3:0] i, input [3:0] j, input signed [2:0] k, output logic [15:0] y0, y1, y2);
 always_ff @(posedge clk) case (i[1:0])
  0: if (j > 2) y0 <= 16'(16'($onehot(16'($unsigned(4'd14))))); else y0 <= 16'((i < j ? (16'($signed(4'd8)) ** 16'($unsigned(j))) : 16'($signed({i, 4'd0}))) >>> 0);
  1: if (j[0]) y0 <= {i, j, i, j} ^ 16'h3c; else y0 <= {j, i, 8'd9};
  2: y0 <= 16'((16'($signed(4'd12)) ** 16'($signed(j))));
  default: if (j[1] ^ i[3]) y0 <= {8'd3, i, ~j} | 16'h11; else y0 <= {~j, i} & 16'hd7;
 endcase
 always_ff @(posedge clk) case (j[1:0])
  0: if (j > 2) y1 <= 16'((96'((96'($signed(4'd9)) ** 96'($signed(j))) < (96'($unsigned(i[1:0])) >> j)) % 96'($signed(i[1:0]))) >>> 80); else y1 <= 16'((96'($clog2((i[0] ? 96'($unsigned({i, j})) : 96'($signed({i, j}))))) / (96'($signed({j, k})) | 96'($unsigned({j, 92'd0}) < 96'($signed(~j))))) >> 87);
  1: if (j[0]) y1 <= {i, j, i, j} ^ 16'h3c; else y1 <= {j, i, 8'd9};
  2: y1 <= 16'((((-96'($signed({i, 4'd0}))) / (-96'($signed({i, j})))) >> j));
  default: if (j[1] ^ i[3]) y1 <= {8'd3, i, ~j} | 16'h11; else y1 <= {~j, i} & 16'hd7;
 endcase
 always_comb case (k[1:0])
  0: if (j > 2) y2 = 16'(($unsigned({~j, 28'd0}) / 32'($signed({j, k}))) >> 23); else y2 = 16'(($signed(i) < $signed(j) ? (($signed(i) < $signed(j) ? 32'($signed({i, 4'd0})) : 32'($signed({i, j}))) - (32'($signed(~j)) / $signed({j, 28'd0}))) : ((-32'($signed(k))) / 32'($clog2($signed({j, 28'd0}))))) >> 23);
  1: if (j[0]) y2 = {i, j, i, j} ^ 16'h3c; else y2 = {j, i, 8'd9};
  2: y2 = 16'((k == 3 ? (32'($signed({j, 28'd0}) == 32'($unsigned({i, j}))) >>> k) : 32'(~(32'($unsigned({i, j})) << {i, k}))) >>> 16);
  default: if (j[1] ^ i[3]) y2 = {8'd3, i, ~j} | 16'h11; else y2 = {~j, i} & 16'hd7;
 endcase
endmodule
