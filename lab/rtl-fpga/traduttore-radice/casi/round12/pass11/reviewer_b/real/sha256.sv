// top=sha clocks=clk=2
module sha(input logic clk, rst_n, init, next, input logic [511:0] block, output logic [255:0] digest, output logic ready, valid);
 localparam logic [0:63][31:0] K = {32'h428a2f98,32'h71374491,32'hb5c0fbcf,32'he9b5dba5,32'h3956c25b,32'h59f111f1,32'h923f82a4,32'hab1c5ed5,32'hd807aa98,32'h12835b01,32'h243185be,32'h550c7dc3,32'h72be5d74,32'h80deb1fe,32'h9bdc06a7,32'hc19bf174,32'he49b69c1,32'hefbe4786,32'h0fc19dc6,32'h240ca1cc,32'h2de92c6f,32'h4a7484aa,32'h5cb0a9dc,32'h76f988da,32'h983e5152,32'ha831c66d,32'hb00327c8,32'hbf597fc7,32'hc6e00bf3,32'hd5a79147,32'h06ca6351,32'h14292967,{32{32'h9b05688c}}};
 localparam logic [7:0][31:0] H0 = {32'h6a09e667,32'hbb67ae85,32'h3c6ef372,32'ha54ff53a,32'h510e527f,32'h9b05688c,32'h1f83d9ab,32'h5be0cd19};
 typedef struct packed {logic [31:0] a,b,c,d,e,f,g,h;} st_t; st_t s, sn; logic [7:0][31:0] H; logic [31:0] W [0:15]; logic [5:0] t; enum logic [1:0] {IDLE,ROUND,DONE} state;
 function automatic [31:0] ror(input [31:0] x, input int n); return (x>>n)|(x<<(32-n)); endfunction
 `define S0(x) (ror(x,2)^ror(x,13)^ror(x,22))
 `define S1(x) (ror(x,6)^ror(x,11)^ror(x,25))
 logic [31:0] w, t1, t2;
 always_comb begin w = t<16 ? W[t[3:0]] : (ror(W[14],17)^ror(W[14],19)^(W[14]>>10)) + W[9] + (ror(W[1],7)^ror(W[1],18)^(W[1]>>3)) + W[0];
  t1 = s.h + `S1(s.e) + ((s.e&s.f)^(~s.e&s.g)) + K[t] + w; t2 = `S0(s.a) + ((s.a&s.b)^(s.a&s.c)^(s.b&s.c)); sn = '{a:t1+t2,b:s.a,c:s.b,d:s.c,e:s.d+t1,f:s.e,g:s.f,h:s.g}; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin state<=IDLE; H<=H0; t<=0; s<='0; W<='{default:'0}; valid<=0; end else unique case (state)
  IDLE: if (init|next) begin for (int i=0;i<16;i++) W[i]<=block[511-32*i-:32]; if (init) begin H<=H0; s<=H0; end else s<=H; t<=0; state<=ROUND; valid<=0; end
  ROUND: begin if (t>=16) begin for (int i=0;i<15;i++) W[i]<=W[i+1]; W[15]<=w; end s<=sn; t<=t+1; if (t==63) state<=DONE; end
  DONE: begin H[7]<=H[7]+s.a; H[6]<=H[6]+s.b; H[5]<=H[5]+s.c; H[4]<=H[4]+s.d; H[3]<=H[3]+s.e; H[2]<=H[2]+s.f; H[1]<=H[1]+s.g; H[0]<=H[0]+s.h; valid<=1; state<=IDLE; end default: state<=IDLE; endcase
 assign ready = state==IDLE; assign digest=H;
endmodule
