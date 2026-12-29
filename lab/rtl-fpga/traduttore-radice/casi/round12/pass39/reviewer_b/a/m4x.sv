module t(input logic clk, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y, output logic z);
 logic [7:0] w [0:3]; logic [7:0] q;
 assign w[0] = a; wire ck2 = w[1][0];
 always_ff @(posedge clk) begin w[1] <= w[0]; w[2] <= w[1]; w[3] <= w[2]; end
 always_ff @(posedge ck2) q <= w[2] ^ w[0];
 assign y = q ^ w[s];
 always_ff @(posedge clk) z <= $past(w[1][1]) ^ $rose(w[2][0]);
endmodule
//C clk=2
