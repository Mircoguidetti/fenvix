module y9(input clk, input rst, input v, input [7:0] a, output logic [7:0] n, output logic [15:0] s);
 // a counter that wraps, written with ++ and then with <=
 always_ff @(posedge clk) if (rst) begin n <= 0; s <= 0; end else begin if (v) begin n++; s <= s + a; end if (n == 8'd200) n <= 0; end
endmodule
