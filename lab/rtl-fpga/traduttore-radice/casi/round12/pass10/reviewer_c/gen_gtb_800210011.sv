module gtb_800210011(input clk, input signed [3:0] i, input [3:0] j, input signed [2:0] k, output logic [15:0] y0, y1, y2);
 always_comb case (k[1:0])
  0: if (j > 2) y0 = 16'(31'($unsigned(i + j)) >>> 15); else y0 = 16'(((31'($unsigned(i + j)) % 31'($unsigned(i[1:0]))) / 31'(31'($signed({i, j})) == 31'($signed(i)))));
  1: if (j[0]) y0 = {i, j, i, j} ^ 16'h3c; else y0 = {j, i, 8'd9};
  2: y0 = 16'((-31'($clog2((31'($signed({i, j})) >>> k)))) >> 22);
  default: if (j[1] ^ i[3]) y0 = {8'd3, i, ~j} | 16'h11; else y0 = {~j, i} & 16'hd7;
 endcase
 always_comb case (j[1:0])
  0: if (j > 2) y1 = 16'((i < j ? $signed({k, 92'd0}) : 96'($signed(k))) >>> 80); else y1 = 16'((96'($signed(j)) % 96'($signed(i))) >> 87);
  1: if (j[0]) y1 = {i, j, i, j} ^ 16'h3c; else y1 = {j, i, 8'd9};
  2: y1 = 16'((96'($signed(4'd6)) % (96'($clog2(96'($unsigned(k)))) % 96'($unsigned(i + j)))) >>> 80);
  default: if (j[1] ^ i[3]) y1 = {8'd3, i, ~j} | 16'h11; else y1 = {~j, i} & 16'hd7;
 endcase
 always_comb case (i[1:0])
  0: if (j > 2) y2 = 16'((((-65'($signed(4'd7))) % 65'($onehot(65'($unsigned(j))))) & $signed({j, 61'd0}))); else y2 = 16'((65'($signed(i + j)) ** 65'($signed(k))));
  1: if (j[0]) y2 = {i, j, i, j} ^ 16'h3c; else y2 = {j, i, 8'd9};
  2: y2 = 16'(65'($clog2(65'($signed(i[1:0])))) >> 56);
  default: if (j[1] ^ i[3]) y2 = {8'd3, i, ~j} | 16'h11; else y2 = {~j, i} & 16'hd7;
 endcase
endmodule
