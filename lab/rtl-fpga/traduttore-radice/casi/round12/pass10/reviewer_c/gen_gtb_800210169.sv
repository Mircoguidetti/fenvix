module gtb_800210169(input clk, input signed [3:0] i, input [3:0] j, input signed [2:0] k, output logic [15:0] y0, y1, y2);
 always_comb case (j[1:0])
  0: if (j > 2) y0 = 16'(64'($unsigned({i, 4'd0})) >> 55); else y0 = 16'((-(64'($signed(i[1:0])) ** 64'($signed(k)))) >> 55);
  1: if (j[0]) y0 = {i, j, i, j} ^ 16'h3c; else y0 = {j, i, 8'd9};
  2: y0 = 16'(($signed({k, 60'd0}) % $signed({k, 60'd0})) >>> 48);
  default: if (j[1] ^ i[3]) y0 = {8'd3, i, ~j} | 16'h11; else y0 = {~j, i} & 16'hd7;
 endcase
 always_ff @(posedge clk) case (i[1:0])
  0: if (j > 2) y1 <= 16'((32'($signed(i + j)) ** 32'($signed(i)))); else y1 <= 16'(32'(~32'(32'($unsigned(k)) >= 32'($unsigned(i + j)))) >> 23);
  1: if (j[0]) y1 <= {i, j, i, j} ^ 16'h3c; else y1 <= {j, i, 8'd9};
  2: y1 <= 16'(32'($signed(i[1:0])));
  default: if (j[1] ^ i[3]) y1 <= {8'd3, i, ~j} | 16'h11; else y1 <= {~j, i} & 16'hd7;
 endcase
 always_comb case (j[1:0])
  0: if (j > 2) y2 = 16'((-16'($unsigned(~j))) >> 7); else y2 = 16'(($signed(i) < $signed(j) ? 16'($signed(i + j)) : 16'($unsigned({i, j}))) >> 7);
  1: if (j[0]) y2 = {i, j, i, j} ^ 16'h3c; else y2 = {j, i, 8'd9};
  2: y2 = 16'(((16'($unsigned(i)) / 16'($signed({i, 4'd0}))) / 16'($unsigned({j, k}))));
  default: if (j[1] ^ i[3]) y2 = {8'd3, i, ~j} | 16'h11; else y2 = {~j, i} & 16'hd7;
 endcase
endmodule
