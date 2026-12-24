module r4_return(input clk, input [7:0] a,b, output logic [7:0] o0,o1);
 function automatic logic [7:0] sat(input logic [7:0] x); if (x>8'd200) return 8'd200; return x+1; endfunction
 logic [7:0] m [2]; always_ff @(posedge clk) m <= '{sat(a), sat(b)}; assign o0=m[0], o1=m[1];
endmodule
