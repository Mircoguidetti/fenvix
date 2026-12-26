module p97(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i - 7) == 6)) v[i] <= ~d; end
  always @(posedge clk) begin if ((((j + 3'd6) <= $signed(4'd4)) || ((6'd14 >= (k | 3'd7)) && ($signed((i / 7)) == $signed(4'd14))))) v[j] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((($signed(4'd15) > ({i[0],i[1]} & {i[0],i[1]})) && ((6'd13 == {{i[0],i[1]}, i}) || ($signed({i[0],i[1]}) > 11)))) m[i] <= d; if (($signed(4'd8) != i[3:1])) m[{{i[0],i[1]}, {i[0],i[1]}}] <= ~d; q <= m[j]; end
endmodule
