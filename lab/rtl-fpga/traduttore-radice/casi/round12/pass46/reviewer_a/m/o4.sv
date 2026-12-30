module o4(input clk, rst_n, en, input signed [7:0] a, w, input [4:0] sh, output logic signed [15:0] y, output logic v);
 logic signed [31:0] acc; logic [2:0] c; wire signed [15:0] p = a * w; wire signed [31:0] r = (acc + (32'sd1 <<< sh)) >>> sh;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= '0; c <= '0; v <= 0; y <= '0; end else begin v <= 0; if (en) begin acc <= (c == 0 ? 32'sd0 : acc) + p; c <= c == 5 ? '0 : c + 1; v <= c == 5; end if (v) y <= r > 32767 ? 16'sh7fff : r < -32768 ? 16'sh8000 : r[15:0]; end
endmodule
