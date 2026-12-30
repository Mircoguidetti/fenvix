module csa64(input logic clk, input logic [63:0][15:0] x, output logic [31:0] s); logic [31:0] sm [64], cy [64]; always_comb begin for (int i=0;i<64;i++) begin if (i==0) begin sm[0] = 32'(x[0]); cy[0]='0; end else begin sm[i] = sm[i-1]^cy[i-1]^32'(x[i]); cy[i] = {(sm[i-1]&cy[i-1])|(sm[i-1]&32'(x[i]))|(cy[i-1]&32'(x[i]))} << 1; end end end always_ff @(posedge clk) s <= sm[64-1]+cy[64-1];
endmodule
