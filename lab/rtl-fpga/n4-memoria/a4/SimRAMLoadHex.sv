// N4, prova A4: copia di SimRAMLoadHex.sv del Verilog di lr10 pubblicato da Parendi (firtool-1.30.0), con lo stesso
// comportamento più quattro misure stampate alla fine della corsa (blocco final):
//   - indirizzo più alto (in voci da 64 bit) letto o scritto: dice se la corsa tocca la memoria sopra i 64 KiB;
//   - numero di scritture e un'impronta (FNV-1a a 64 bit) della sequenza (indirizzo, maschera, dato) delle scritture;
//   - impronta del contenuto finale delle prime 8.192 voci (64 KiB).
// Le misure non cambiano il circuito: leggono solo i segnali della memoria.
module SimRAMLoadHex #(parameter SIZE=8192,
                     parameter BITS=8,
                     parameter LANES=8,
                     parameter ADDR_BITS = $clog2(SIZE)
)
(
   input  wire [ADDR_BITS - 1 : 0] addr,
   input  wire [BITS * LANES - 1 : 0] wdata,
   input  wire [LANES - 1 : 0] wstrb,
   input  wire wen,
   input  wire ren,
   input  wire clock,
   input  wire reset,
   output wire [BITS * LANES - 1 : 0] rdata
);

   logic [BITS * LANES - 1 : 0] storage [0 : SIZE - 1];

   typedef logic [7:0][255:0] sstr_t;
   logic [63:0] cycle_counter = '0;
   always_ff @(posedge clock) cycle_counter <= cycle_counter + 1;
`ifndef SYNTHESIS
   initial begin: load_data
       sstr_t filename = '0;
       if (!$value$plusargs("binary=%s", filename)) begin
           $display("+binary=HEXFILE is required.");
           $stop;
       end
       $readmemh(filename, storage);
   end
`endif
   logic [ADDR_BITS - 1 : 0] addr_q;
   always_ff @(posedge clock) begin
       if (wen) begin
           for (int i = 0; i < LANES; i = i + 1) begin
               if (wstrb[i]) begin
                   storage[addr][i * BITS +: BITS] <= wdata[i * BITS +: BITS];
               end
           end
       end
       if (ren) begin
           addr_q <= addr;
       end
   end
   assign rdata = storage[addr_q];

   // ---- misure N4 A4 ----
   logic [63:0] n4_max_addr = '0, n4_scritture = '0, n4_letture = '0, n4_impronta = 64'hcbf29ce484222325;
   logic [63:0] n4_ultimo_ciclo_scrittura = '0;
   always_ff @(posedge clock) begin
       if (!reset && (wen || ren) && 64'(addr) > n4_max_addr) n4_max_addr <= 64'(addr);
       if (!reset && ren) n4_letture <= n4_letture + 1;
       if (!reset && wen && wstrb != 0) begin
           n4_scritture <= n4_scritture + 1;
           n4_ultimo_ciclo_scrittura <= cycle_counter;
           n4_impronta <= ((n4_impronta ^ (64'(addr) << 8 | 64'(wstrb))) * 64'h100000001b3 ^ 64'(wdata)) * 64'h100000001b3;
       end
   end
   final begin
       logic [63:0] h;
       h = 64'hcbf29ce484222325;
       for (int j = 0; j < 8192 && j < SIZE; j = j + 1) h = (h ^ 64'(storage[j])) * 64'h100000001b3;
       $display("N4A4 SIZE %0d max_addr %0d letture %0d scritture %0d ultimo_ciclo_scrittura %0d impronta_scritture %016h impronta_64KiB %016h",
                SIZE, n4_max_addr, n4_letture, n4_scritture, n4_ultimo_ciclo_scrittura, n4_impronta, h);
   end
endmodule
