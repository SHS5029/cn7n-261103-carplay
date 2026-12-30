import hmgapi.engine.CarMap;
import hmgapi.engine.Json;
import hmgapi.engine.SystemCheck;
import java.nio.file.*;
import java.util.*;
import java.util.regex.*;

/** 무선 모드 2.4.11 소스가 쓰는 지점(코드에 적힌 id와 mod.json 선언)이 지금 이 차의 지도에 있는가. 없는 것을 찍는다 */
public class UsedPoints {
    public static void main(String[] a) throws Exception {
        String root = a[0], modJson = a[1], src = a[2], catalogue = a[3];
        Set<String> ids = new HashSet<String>(Files.readAllLines(Paths.get(catalogue)));
        Set<String> used = new TreeSet<String>();
        for (Object o : ((Map<?, ?>) ((Map<?, ?>) Json.object(new String(Files.readAllBytes(Paths.get(modJson)), "UTF-8")).get("hooks")).get("points")).keySet()) used.add("" + o);
        Pattern p = Pattern.compile("\"([a-z0-9]+(?:\\.[a-z0-9_]+)+)\"");
        try (java.util.stream.Stream<Path> s = Files.walk(Paths.get(src))) {
            for (Path f : (Iterable<Path>) s.filter(x -> x.toString().endsWith(".java"))::iterator) {
                Matcher m = p.matcher(new String(Files.readAllBytes(f), "UTF-8"));
                while (m.find()) if (ids.contains(m.group(1))) used.add(m.group(1));
            }
        }
        CarMap m = CarMap.load(root, new SystemCheck.Facts(root, null), new HashMap<String, Object>());
        List<String> no = new ArrayList<String>();
        for (String id : used) if (!m.points.containsKey(id)) no.add(id);
        System.out.println(m.describe());
        System.out.println("used=" + used.size() + " unmapped=" + no.size() + " " + no);
    }
}
