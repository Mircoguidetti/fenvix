module p85(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((({i[0],i[1]} * 5) > $signed(4'd14)) && ((13 > j) && (i[1:0] != 14)))) v[i +: 3] <= (i[1:0] / 7); end
  always @(posedge clk) begin if (!(2 < i)) v[i +: 3] <= d; if (((($signed((i[1:0] << 2)) < 5) && (i > 8)) || ($signed(4'd4) > $signed(j)))) v[j +: 3] <= ~d; if (((i[2:1] & 5) < 13)) v[j +: 3] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((!((i & {i[0],i[1]}) > 5'd1) || (($signed(({i[0],i[1]} & {i[0],i[1]})) > 5'd6) || ({i[0],i[1]} > $signed(4'd4))))) m[j] <= d; else if ((($signed((i ^ 4)) < $signed(4'd15)) && ({i, i[1:0]} != 11))) m[(i % 3)] <= ~d; q <= m[j]; end
endmodule
