helpFunction()
{
    echo ""
    echo "Usage: $0 [-a yes|no] [-b yes|no] [-f dev|staging|uat|prod]"
    echo ""
    echo -e "\t-a : Build APK (yes|y|Y|Yes) — optional"
    echo -e "\t-b : Run build_runner (yes|y|Y|Yes) — optional"
    echo -e "\t-f : Flavor(s) to use, comma or space separated (default: dev)"
    echo ""
    echo "Examples:"
    echo -e "\t./run_build.sh                  # clean & get for dev"
    echo -e "\t./run_build.sh -a yes           # clean & build APK for dev"
    echo -e "\t./run_build.sh -b yes -f prod   # clean, get & run build_runner for prod"
    echo -e "\t./run_build.sh -a yes -b yes -f prod   # clean, get, build_runner & build APK for prod"
    echo -e "\t./run_build.sh -a yes -f \"dev,staging,prod\"   # build release APK for multiple flavors"
    echo ""
    exit 1
}

# Default values
buildApk="no"
buildRunner="no"
flavors="dev"

while getopts "a:b:f:" opt; do
    case "$opt" in
        a ) buildApk="$OPTARG" ;;
        b ) buildRunner="$OPTARG" ;;
        f ) flavors="$OPTARG" ;;
        ? ) helpFunction ;;
    esac
done

# Support comma or space separated flavors: -f "dev,staging,prod"
IFS=', ' read -r -a flavorList <<< "$flavors"

for flavor in "${flavorList[@]}"; do
    if [[ ! -f "lib/main_${flavor}.dart" ]]; then
        echo "❌ Error: Entry file lib/main_${flavor}.dart not found!"
        exit 1
    fi
done

# Construct pipeline description
commandDescription="🧹 Clean → 📦 Pub Get"
if [[ "$buildRunner" =~ ^([yY][eE][sS]?|[yY])$ ]]; then
    commandDescription+=" → ⚙️ Build Runner"
fi
if [[ "$buildApk" =~ ^([yY][eE][sS]?|[yY])$ ]]; then
    commandDescription+=" → 📲 Build APK"
fi

echo "✅ Flavor(s): ${flavorList[*]}"
echo "🔗 Pipeline: $commandDescription"

# Execute commands
fvm flutter clean
fvm flutter pub get

if [[ "$buildRunner" =~ ^([yY][eE][sS]?|[yY])$ ]]; then
    echo "⚙️ Running build_runner..."
    fvm dart run build_runner build --delete-conflicting-outputs
fi

if [[ "$buildApk" =~ ^([yY][eE][sS]?|[yY])$ ]]; then
    for flavor in "${flavorList[@]}"; do
        mainFile="lib/main_${flavor}.dart"
        echo "📦 Building APK for $flavor..."
        fvm flutter build apk --flavor "$flavor" -t "$mainFile" --release
    done
else
    echo "✅ Done. No APK built."
fi
