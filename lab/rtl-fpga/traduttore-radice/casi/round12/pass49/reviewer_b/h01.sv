//C clk=2
// notes: index that wraps after a loop with break; insertion sort hardware, signed index
module h01(input clk, input ins, input [7:0] k, output logic [7:0] s [6], output logic [2:0] n);
 always_ff @(posedge clk) begin int j; logic [7:0] t [6]; t = s; if (ins) begin for (j = 4; j >= 0; j--) if (t[j] > k) t[j+1] = t[j]; else break; t[j+1] = k; n <= n + (n < 6); end s <= t; end
endmodule
