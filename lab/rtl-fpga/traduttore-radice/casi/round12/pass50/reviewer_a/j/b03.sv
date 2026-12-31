module t(input clk, rst, input [31:0] a, input v, output logic [31:0] y, output logic [4:0] lz, output logic ov);
 function automatic [4:0] f(input [31:0] x); casez (x) 32'b1???????????????????????????????: f=0; default: f = x[30:16]!=0 ? 5'(clz16({x[30:16],1'b1})+1) : 5'(16+clz16(x[15:0])); endcase endfunction
 function automatic [4:0] clz16(input [15:0] x); clz16=16; for (int i=0;i<16;i++) if (x[i]) clz16=5'(15-i); endfunction
 logic [31:0] r; always_ff @(posedge clk) if (rst) {ov,r}<='0; else begin ov<=v; if (v) r<=a; end assign lz=f(r); assign y=r<<lz;
endmodule
