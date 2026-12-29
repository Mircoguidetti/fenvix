// $past / $stable, assertion, of split var; wire also read by always_ff with iff
module g6(input clk, input rst, input [7:0] d, input en, output logic [7:0] q, output logic s);
 logic [7:0] h [0:2]; assign h[0]=d&{8{en}}; always_ff @(posedge clk iff !rst) begin h[1]<=h[0]; h[2]<=h[1]; end
 always_ff @(posedge clk) begin q<=$past(h[1])+h[0]; s<=$stable(h[2]); end
 assert property (@(posedge clk) disable iff (rst) h[2]==$past(h[1]) || 1);
endmodule
