// top=t
module t(input clk, input [7:0] req, input [7:0][3:0] pr, output logic [3:0] n);
 wire [7:0] none; assign none[0]=1'b1; for (genvar i=1;i<8;i++) assign none[i]=none[i-1]&~req[i-1];
 function automatic logic [2:0] enc(input logic [7:0] x); enc='0; for (int i=0;i<8;i++) if (x[i]) enc |= 3'(i); endfunction
 always_comb begin n='0; if (none[7]==1'b0) n={1'b1,enc(none&req)}; end
endmodule
