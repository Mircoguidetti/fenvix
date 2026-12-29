module t(input logic clk, input logic [7:0] a, input logic en, input logic [1:0] s, output logic [7:0] y);
 logic [7:0] w [0:3];
 function automatic logic [7:0] f(input logic [1:0] k); return w[k] + 1; endfunction
 assign w[0] = f(s | 2'd1); 
 always_ff @(posedge clk) begin w[1] <= a; w[2] <= f(0); w[3] <= f(s); end
 assign y = f(s);
endmodule
