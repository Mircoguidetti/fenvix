// Esperimento 3: executor Spark con dati in cache nell'heap.
//
//   gen <pools> <out> <righe> <seme>          genera i dati (Parquet)
//   run <rdd|df> <dati> <quotaCalda> <ctl> <livello>
//        carica in cache, poi legge di continuo solo le partizioni recenti
//        finche' non compare il file <ctl>/stop.
//        livello: MEMORY_ONLY, MEMORY_AND_DISK (default di cache()), OFF_HEAP
//
// Dati: un registro di eventi di un negozio online (visite, carrelli, acquisti),
// 20 giorni. Valori generati in modo verosimile: nomi, citta' e user agent da Faker,
// testo delle recensioni con parole inglesi vere pescate secondo la loro frequenza
// reale (wordfreq), prezzi lognormali, utenti e prodotti con distribuzione sbilanciata.
import org.apache.spark.Partitioner;
import org.apache.spark.api.java.JavaRDD;
import org.apache.spark.api.java.JavaSparkContext;
import org.apache.spark.rdd.PartitionPruningRDD;
import org.apache.spark.sql.*;
import org.apache.spark.sql.types.*;
import org.apache.spark.storage.StorageLevel;
import scala.Tuple2;

import java.io.*;
import java.nio.file.*;
import java.util.*;

import static org.apache.spark.sql.functions.*;

public class Exp3 {
    static final int DAYS = 20, PARTS_PER_DAY = 10, PARTS = DAYS * PARTS_PER_DAY;
    static final long DAY0 = 1793836800000L; // 2026-11-04 00:00 UTC

    static String date(int d) {
        return java.time.LocalDate.of(2026, 11, 4).plusDays(d).toString();
    }

    // ---------------------------------------------------------------- generatore
    static class Pools implements Serializable {
        String[] words; double[] wcum;
        String[] cc = {"US", "IT", "DE", "FR", "ES", "GB", "NL", "PL"};
        double[] ccw = {0.34, 0.14, 0.14, 0.11, 0.09, 0.09, 0.05, 0.04};
        Map<String, String[]> first = new HashMap<>(), last = new HashMap<>(), city = new HashMap<>();
        String[] ua, domains;
        String[] cats = {"Electronics", "Home & Kitchen", "Books", "Clothing", "Shoes", "Toys & Games",
                "Sports & Outdoors", "Beauty", "Health", "Garden", "Automotive", "Pet Supplies", "Office",
                "Music", "Movies", "Grocery", "Baby", "Jewelry", "Tools", "Video Games", "Computers",
                "Cell Phones", "Cameras", "Furniture", "Lighting", "Crafts", "Luggage", "Watches",
                "Kitchen Appliances", "Musical Instruments", "Software", "Industrial", "Bedding",
                "Bath", "Storage", "Party Supplies", "Outdoor Cooking", "Fitness", "Cycling", "Camping"};

        Pools(String dir) throws IOException {
            List<String> w = new ArrayList<>(); List<Double> f = new ArrayList<>();
            for (String l : Files.readAllLines(Paths.get(dir, "words.tsv"))) {
                String[] p = l.split("\t"); w.add(p[0]); f.add(Double.parseDouble(p[1]));
            }
            words = w.toArray(new String[0]); wcum = new double[words.length];
            double s = 0; for (int i = 0; i < wcum.length; i++) { s += f.get(i); wcum[i] = s; }
            for (int i = 0; i < wcum.length; i++) wcum[i] /= s;
            for (String l : Files.readAllLines(Paths.get(dir, "people.tsv"))) {
                String[] p = l.split("\t"); String[] v = p[2].split("\\|");
                (p[1].equals("first") ? first : p[1].equals("last") ? last : city).put(p[0], v);
            }
            ua = Files.readAllLines(Paths.get(dir, "ua.txt")).toArray(new String[0]);
            domains = Files.readAllLines(Paths.get(dir, "domains.txt")).toArray(new String[0]);
        }

        String word(Random r) {
            int i = Arrays.binarySearch(wcum, r.nextDouble());
            return words[i < 0 ? Math.min(-i - 1, words.length - 1) : i];
        }

        String rareWord(Random r) { return words[300 + r.nextInt(12000)]; }

        String review(Random r) {
            int n = 8 + (int) (Math.abs(r.nextGaussian()) * 30);
            StringBuilder b = new StringBuilder();
            boolean cap = true;
            for (int i = 0; i < n; i++) {
                String x = word(r);
                if (cap) { x = Character.toUpperCase(x.charAt(0)) + x.substring(1); cap = false; }
                if (b.length() > 0) b.append(' ');
                b.append(x);
                if (r.nextDouble() < 0.08) { b.append(r.nextDouble() < 0.8 ? "." : "!"); cap = true; }
                else if (r.nextDouble() < 0.05) b.append(',');
            }
            b.append('.');
            return b.toString();
        }
    }

    static Row genRow(Pools P, Random r, long eventId) {
        int day = r.nextInt(DAYS);
        long ts = DAY0 + day * 86400000L + (long) (r.nextDouble() * 86400000L);
        // utenti: 2 milioni, distribuzione sbilanciata (pochi utenti fanno molti eventi)
        long user = (long) (2_000_000 * Math.pow(r.nextDouble(), 2.5));
        Random ur = new Random(user * 0x9E3779B97F4A7C15L + 7);
        double c = ur.nextDouble(); int ci = 0;
        for (double acc = P.ccw[0]; c > acc && ci < P.cc.length - 1; ) acc += P.ccw[++ci];
        String cc = P.cc[ci];
        String[] fs = P.first.get(cc), ls = P.last.get(cc), cs = P.city.get(cc);
        String fn = fs[ur.nextInt(fs.length)], ln = ls[ur.nextInt(ls.length)];
        String name = fn + " " + ln;
        String email = (fn + (ur.nextBoolean() ? "." : "") + ln + (ur.nextInt(3) == 0 ? "" : String.valueOf(ur.nextInt(2000))))
                .toLowerCase().replace(' ', '_') + "@" + P.domains[ur.nextInt(P.domains.length)];
        String city = cs[ur.nextInt(cs.length)];
        String ua = P.ua[ur.nextInt(P.ua.length)];
        long sess = ts / 1_800_000L;
        Random sr = new Random(user * 31 + sess);
        String sessionId = Long.toHexString(sr.nextLong() | 0x1000000000000000L);
        String ip = (1 + sr.nextInt(223)) + "." + sr.nextInt(256) + "." + sr.nextInt(256) + "." + (1 + sr.nextInt(254));
        // prodotti: 300 mila, distribuzione sbilanciata
        int prod = (int) (300_000 * Math.pow(r.nextDouble(), 2.0));
        Random pr = new Random(prod * 1_000_003L + 11);
        String brand = P.rareWord(pr); brand = Character.toUpperCase(brand.charAt(0)) + brand.substring(1);
        String pname = brand + " " + P.rareWord(pr) + " " + P.rareWord(pr) + " " +
                (char) ('A' + pr.nextInt(26)) + (char) ('A' + pr.nextInt(26)) + "-" + (100 + pr.nextInt(9900));
        String cat = P.cats[pr.nextInt(P.cats.length)];
        double base = Math.exp(2.5 + 1.2 * pr.nextGaussian());
        double price = Math.round(base * (0.9 + 0.2 * r.nextDouble()) * 100) / 100.0;
        double t = r.nextDouble();
        String type = t < 0.78 ? "view" : t < 0.93 ? "add_to_cart" : "purchase";
        int qty = type.equals("view") ? 1 : 1 + (int) Math.floor(-Math.log(1 - r.nextDouble()) * 0.7);
        String cur = switch (cc) { case "US" -> "USD"; case "GB" -> "GBP"; case "PL" -> "PLN"; default -> "EUR"; };
        String[] refs = {"search", "home", "email", "ads", "social", "recommendation"};
        String url = "https://shop.example.com/p/" + prod + "-" + pname.toLowerCase().replaceAll("[^a-z0-9]+", "-")
                + "?ref=" + refs[r.nextInt(refs.length)] + (r.nextInt(4) == 0 ? "&utm_campaign=c" + r.nextInt(5000) : "");
        String review = (type.equals("purchase") || r.nextDouble() < 0.05) && r.nextDouble() < 0.6 ? P.review(r) : null;
        return RowFactory.create(eventId, ts, date(day), user, name, email, cc, city, ip, sessionId, ua,
                (long) prod, pname, cat, price, qty, cur, type, url, review);
    }

    static StructType schema() {
        return new StructType()
                .add("event_id", DataTypes.LongType).add("ts", DataTypes.LongType).add("date", DataTypes.StringType)
                .add("user_id", DataTypes.LongType).add("user_name", DataTypes.StringType).add("email", DataTypes.StringType)
                .add("country", DataTypes.StringType).add("city", DataTypes.StringType).add("ip", DataTypes.StringType)
                .add("session_id", DataTypes.StringType).add("user_agent", DataTypes.StringType)
                .add("product_id", DataTypes.LongType).add("product_name", DataTypes.StringType)
                .add("category", DataTypes.StringType).add("price", DataTypes.DoubleType)
                .add("quantity", DataTypes.IntegerType).add("currency", DataTypes.StringType)
                .add("event_type", DataTypes.StringType).add("url", DataTypes.StringType)
                .add("review", DataTypes.StringType);
    }

    // ---------------------------------------------------------------- oggetti Java (RDD)
    public static class Event implements Serializable {
        public long eventId, ts, userId, productId; public int quantity; public double price;
        public String date, userName, email, country, city, ip, sessionId, userAgent, productName,
                category, currency, eventType, url, review;

        static Event of(Row r) {
            Event e = new Event();
            e.eventId = r.getLong(0); e.ts = r.getLong(1); e.date = r.getString(2); e.userId = r.getLong(3);
            e.userName = r.getString(4); e.email = r.getString(5); e.country = r.getString(6); e.city = r.getString(7);
            e.ip = r.getString(8); e.sessionId = r.getString(9); e.userAgent = r.getString(10);
            e.productId = r.getLong(11); e.productName = r.getString(12); e.category = r.getString(13);
            e.price = r.getDouble(14); e.quantity = r.getInt(15); e.currency = r.getString(16);
            e.eventType = r.getString(17); e.url = r.getString(18); e.review = r.isNullAt(19) ? null : r.getString(19);
            return e;
        }
    }

    // partizione = giorno * 10 + (event_id % 10): le partizioni di un giorno sono vicine
    public static class DayPartitioner extends Partitioner {
        public int numPartitions() { return PARTS; }
        public int getPartition(Object key) {
            String k = (String) key; // "yyyy-mm-dd#eventId"
            int day = (int) (java.time.LocalDate.parse(k.substring(0, 10)).toEpochDay()
                    - java.time.LocalDate.of(2026, 11, 4).toEpochDay());
            long id = Long.parseLong(k.substring(11));
            return day * PARTS_PER_DAY + (int) Math.floorMod(id, PARTS_PER_DAY);
        }
        @Override public boolean equals(Object o) { return o instanceof DayPartitioner; }
        @Override public int hashCode() { return 7; }
    }

    public static class Keep extends scala.runtime.AbstractFunction1<Object, Object> implements Serializable {
        final int lo;
        Keep(int lo) { this.lo = lo; }
        public Object apply(Object idx) { return ((Integer) idx) >= lo; }
    }

    // ---------------------------------------------------------------- main
    public static void main(String[] a) throws Exception {
        SparkSession spark = SparkSession.builder().appName("exp3-" + String.join("-", a).replace('/', '_')).getOrCreate();
        JavaSparkContext jsc = new JavaSparkContext(spark.sparkContext());
        if (a[0].equals("gen")) {
            String pools = a[1], out = a[2]; long rows = Long.parseLong(a[3]); long seed = Long.parseLong(a[4]);
            int np = 64; long per = rows / np;
            Pools P = new Pools(pools);
            var bp = jsc.broadcast(P);
            JavaRDD<Row> rdd = jsc.parallelize(java.util.stream.IntStream.range(0, np).boxed().toList(), np)
                    .flatMap(p -> {
                        Pools Q = bp.value(); Random r = new Random(seed * 1_000_003L + p);
                        List<Row> l = new ArrayList<>((int) per);
                        for (long i = 0; i < per; i++) l.add(genRow(Q, r, p * 1_000_000_000L + i * 7 + r.nextInt(7)));
                        return l.iterator();
                    });
            spark.createDataFrame(rdd, schema()).write().mode("overwrite").parquet(out);
            System.out.println("GEN done " + rows);
            return;
        }
        String mode = a[1], data = a[2]; double hot = Double.parseDouble(a[3]);
        Path ctl = Paths.get(a[4]); StorageLevel lvl = StorageLevel.fromString(a[5]);
        Files.createDirectories(ctl);
        int hotDays = (int) Math.round(DAYS * hot);
        int hotFromPart = (DAYS - hotDays) * PARTS_PER_DAY;
        Dataset<Row> src = spark.read().parquet(data);
        long t0 = System.currentTimeMillis();
        PrintWriter log = new PrintWriter(new FileWriter(ctl.resolve("queries.log").toFile(), true), true);
        if (mode.equals("rdd")) {
            JavaRDD<Event> ev = src.javaRDD()
                    .mapToPair(r -> new Tuple2<>(r.getString(2) + "#" + r.getLong(0), r))
                    .partitionBy(new DayPartitioner())
                    .map(t -> Event.of(t._2()));
            ev.setName("events-rdd").persist(lvl);
            long n = ev.count();
            Files.writeString(ctl.resolve("READY"), "rows=" + n + " rddId=" + ev.id() + " loadMs=" + (System.currentTimeMillis() - t0)
                    + " appId=" + jsc.sc().applicationId() + " hotFromPart=" + hotFromPart + "\n");
            JavaRDD<Event> hotRdd = JavaRDD.fromRDD(PartitionPruningRDD.create(ev.rdd(), new Keep(hotFromPart)),
                    scala.reflect.ClassTag$.MODULE$.apply(Event.class));
            long q = 0;
            while (!Files.exists(ctl.resolve("stop"))) {
                long s = System.nanoTime();
                List<Tuple2<String, Double>> res = hotRdd.mapToPair(e -> new Tuple2<>(e.country, e.price * e.quantity))
                        .reduceByKey(Double::sum).collect();
                q++;
                log.println(System.currentTimeMillis() + " q=" + q + " ms=" + (System.nanoTime() - s) / 1_000_000 + " groups=" + res.size());
                Thread.sleep(500);
            }
        } else {
            Dataset<Row> df = src.repartitionByRange(PARTS, col("date"), col("event_id"));
            df.persist(lvl);
            long n = df.count();
            // quali date stanno in ogni partizione della cache (letto una volta, prima delle misure)
            try (PrintWriter pw = new PrintWriter(ctl.resolve("partmap.txt").toFile())) {
                for (Row r : df.select(spark_partition_id().as("p"), col("date")).groupBy("p")
                        .agg(min("date"), max("date"), count(lit(1))).orderBy("p").collectAsList())
                    pw.println(r.getInt(0) + " " + r.getString(1) + " " + r.getString(2) + " " + r.getLong(3));
            }
            List<String> hotDates = new ArrayList<>();
            for (int d = DAYS - hotDays; d < DAYS; d++) hotDates.add(date(d));
            Files.writeString(ctl.resolve("READY"), "rows=" + n + " loadMs=" + (System.currentTimeMillis() - t0)
                    + " appId=" + jsc.sc().applicationId() + " hotDates=" + hotDates + "\n");
            long q = 0;
            while (!Files.exists(ctl.resolve("stop"))) {
                long s = System.nanoTime();
                List<Row> res = df.filter(col("date").isin(hotDates.toArray()))
                        .groupBy("country").agg(sum(col("price").multiply(col("quantity"))), count(lit(1))).collectAsList();
                q++;
                log.println(System.currentTimeMillis() + " q=" + q + " ms=" + (System.nanoTime() - s) / 1_000_000 + " groups=" + res.size());
                Thread.sleep(500);
            }
        }
        spark.stop();
    }
}
