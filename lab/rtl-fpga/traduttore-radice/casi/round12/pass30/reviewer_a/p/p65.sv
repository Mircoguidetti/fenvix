module p65(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (({2{i[3:1]}} == $signed(4'd5))) v[j +: 3] <= e; else if ((((i[1:0] & 3'd5) > 6'd1) || !((i + j) == $signed(4'd3)))) v[0] <= ~d; else if (((((i / 7) == 6'd11) && ({i[0],i[1]} <= $signed(4'd7))) && (((~i[3:1]) >= $signed(4'd0)) && ($signed(4'd7) != $signed({i, 1'b0, i}))))) v[2] <= (k & i); end
  always @(posedge clk) begin if (((i < 6'd13) || ((i >> 0) <= $signed(4'd0)))) v[i +: 3] <= ~d; else if ((i[3:1] >= $signed(4'd1))) v[j[1:0]] <= ~d; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((i <= 11) || ((6'd9 > $signed({i[0],i[1]})) && (((6'd6 != (j & 3'd1)) ? i[1:0] : i[1:0]) < 2)))) m[i] <= d; else if (($signed((i[1:0] / 2)) != 12)) m[(k % 6)] <= ~d; q <= m[j]; end
endmodule
