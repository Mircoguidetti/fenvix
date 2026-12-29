module t(input logic clk, input logic [3:0] d, input logic [2:0] s, output logic [3:0] y, output logic eq, output logic [15:0] all, output logic [5:0] sum);
 logic [3:0] a [0:5], b [5:0], c [0:3]; 
 always_ff @(posedge clk) begin a[0] <= d; a[1:5] <= a[0:4]; b <= a; c <= '{0: d, 3: a[5], default: 4'h7}; eq <= a[1:3] == a[3:5]; end
 assign y = b[s]; assign all = {c[0],c[1],c[2],c[3]}; always_comb begin sum = 0; foreach (b[i]) sum += b[i]; end
endmodule
